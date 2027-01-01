#!/usr/bin/env python3
"""Read immutable Git trees, including archived matched_v2 attempts. No checkout.
Run from the repository root. Use --pins FILE for a ref -> commit JSON snapshot.
--regen FILE accepts independently regenerated SHA256 maps keyed by SHA-IMAGE.
Exit 1 on contradictions, 2 on incomplete evidence alone, 0 on clean checks.
A match covers the recorded bytes only. No external paths in receipts are opened.
"""
import argparse
import collections
import functools
import hashlib
import json
from pathlib import PurePosixPath as Path
import random
import re
import numpy as np
import struct
import subprocess
import sys


def git(*args):
    return subprocess.check_output(['git', *args])


def sha(data):
    return hashlib.sha256(data).hexdigest()


def canonical(obj):
    return json.dumps(obj, sort_keys=True, separators=(',', ':')).encode()


@functools.lru_cache(maxsize=4096)
def blob(spec):
    proc = subprocess.run(['git', 'cat-file', 'blob', spec], capture_output=True)
    return proc.stdout if not proc.returncode else None


@functools.lru_cache(None)
def projection(spec, layer, family):
    data = blob(spec)
    n, = struct.unpack_from('<Q', data)
    meta = json.loads(data[8:8+n])
    name = 'mlp.gate' if family == 'gate' else 'self_attn.' + family
    desc = meta[f'model.layers.{layer}.{name}_proj.weight']
    rows, cols = desc['shape']
    assert desc['dtype'] == 'F32'
    values = struct.unpack_from(f'<{rows*cols}f', data, 8+n+desc['data_offsets'][0])
    scale = max(map(abs, values))
    code = {0: 0, scale: 1, -scale: 2}
    return bytes(code[values[j*cols+i]] for i in range(cols) for j in range(rows))


def op(codes, p):
    return b''.join(codes[i+g:i+g+p] for g in range(0, 128, p)
                    for i in range(0, len(codes), 128))


def packed(codes, p):
    return ''.join('%0*X\n' % (p//2, sum(v << (2*k) for k, v in
                   enumerate(codes[i:i+p]))) for i in range(0, len(codes), p)).encode()


def rearrange(codes):
    result = bytearray(codes)
    for start in range(0, len(codes), 512):
        for k in range(8):
            sl = slice(start+k, start+512, 8)
            result[sl] = bytes(sorted(codes[sl]))
    return bytes(result)


def snapshot():
    refs = git('for-each-ref', '--format=%(refname:short)', 'refs/remotes/origin').decode().split()
    return {r: git('rev-parse', r).decode().strip() for r in refs if
            r in ('origin/main', 'origin/codex/wp02-single-slot') or
            re.match('origin/cursor/(fccm-matched-v2-|vivado-wp11-|geometry-vs-seed-analysis-7dba|'
                     'netlist-topology-compare-a7ec|equivalence-exact-path-5dfd)', r)}


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--pins', type=argparse.FileType('r'))
parser.add_argument('--regen', type=argparse.FileType('r'))
parser.add_argument('--out', type=argparse.FileType('w'), default=sys.stdout)
args = parser.parse_args()
pins = json.load(args.pins) if args.pins else snapshot()
regen = json.load(args.regen) if args.regen else {}
main = pins['origin/main']
model = main + ':model/checkpoint/model.safetensors'
images = {'T16': projection(model, 0, 'q'), 'PR16': projection(model, 1, 'q'),
          'T2': projection(model, 0, 'k')[:2048], 'T32': projection(model, 1, 'gate')}
# PILOT7, fpga/p_storage/memory.py. The sign generator is indexed by coordinate.
sign = np.random.default_rng([7,0x5349474E,0]).integers(0,2,size=2048)
perm = np.random.default_rng([7,0x5045524D,0]).permutation(2048)
pilot = bytearray(2048)
for i in perm[676:]:
    pilot[i] = 1+int(sign[i])
images['PILOT7'] = bytes(pilot)
logical = {k: sha(b''.join(b'%x\n' % n for n in v)) for k,v in images.items()}
synthetic = rearrange(op(images['T16'], 8))
trees = {}
versions = collections.defaultdict(list)
counts = collections.Counter()
for ref, rev in pins.items():
    if not re.fullmatch('[0-9a-f]{40}', rev):
        raise ValueError(rev)
    tree = {}
    for line in git('ls-tree', '-r', rev, 'results', 'sealed').decode().splitlines():
        attr, path = line.split('\t', 1)
        oid = attr.split()[-1]
        tree[path] = oid
        if path.startswith('results/') or ref == 'origin/main':
            versions[path,oid].append(ref)
    trees[ref] = tree


def record(test, actual, expected, subject=''):
    state = ('unknown' if actual is None or expected is None else
             'ok' if actual == expected else 'mismatch')
    counts[state, test] += 1
    print(json.dumps(dict(ref=ref, path=path, test=test, state=state,
                          subject=subject, actual=actual, expected=expected)), file=args.out)


def digest(test, data, expected, subject):
    record(test, sha(data) if data is not None else None, expected, subject)


def read(rel):
    oid = tree.get(str(rel))
    return blob(oid) if oid else None


def source(pin, rel, expected, test):
    if not rel or not expected:
        record(test, None, expected, rel)
        return
    content = blob(pin+':'+rel) if re.fullmatch('[a-f0-9]{7,40}',pin) else None
    digest(test, content, expected, rel)


def check_meta(d, intervention):
    image = str(d.get('image','')).upper()
    if image not in images or not d.get('p'):
        return
    p = d['p']
    codes = synthetic if intervention else op(images[image], p)
    for field, value in [('word_digest',sha(packed(codes,p))), ('op_stream_digest',sha(codes)),
                         ('rowmajor_logical_digest',logical[image])]:
        if field in d:
            record(field, d[field], value, image)


def check_receipt(d):
    pin = d.get('git_sha') or ''
    conf = d.get('configuration') or {}
    for name in ['configuration_sha256','config_digest']:
        record(name, sha(canonical(conf)) if conf else None, d.get(name))
    for key in ['image_sha256','logical_trits_sha256']:
        if d.get('image_id') in logical:
            record(key, d.get(key), logical[d['image_id']])
    clock = conf.get('clock',{})
    if clock.get('constraint_template'):
        source(pin,clock['constraint_template'],clock.get('constraint_template_sha256'),'xdc')
    for row in conf.get('source_closure',[]):
        rel = row['path']
        if rel.startswith('fpga/gen/'):
            generated = regen.get(pin+'-'+d['image_id'],{}).get(rel)
            record('generated', generated, row.get('sha256'), rel)
        else:
            source(pin,rel,row.get('sha256'),'rtl')
    if d['experiment_id'].startswith('matched_v2'):
        record('matched_unit_in_closure',any('matched_weight_unit.sv' in f['path']
               for f in conf.get('source_closure',[])),True)
    res = d.get('resources',{})
    if res.get('routed_fmax_mhz') is not None:
        record('timed_route', d.get('route_legal'),True)
        record('timed_label', res.get('routed_fmax_mhz_label'),'nextpnr_timed')
    if d.get('synthesis_manifest'):
        m = d['synthesis_manifest']
        for rel, key in [(m['path'],'sha256'),(str(Path(m['path']).with_name('synth.ys')),'synth_script_sha256')]:
            if m.get(key):
                data = read(rel)
                if data is None and rel.startswith('runs/'):
                    data = blob(pins[ref]+':'+rel)
                digest('synthesis_manifest' if key=='sha256' else 'synth_script',data,m[key],rel)
    seed = re.search(r'_s(\d+)_',Path(path).name)
    if seed:
        record('filename_seed',int(seed[1]),d['seed']['implementation'])


def check_status(d):
    if d.get('receipt_sha256'):
        name = Path(d['receipt_path']).name
        candidates = [parent/name, parent/'receipt_publish'/name, parent/'experiment_receipt.json',
                      Path('results')/name]
        child = next((read(k) for k in candidates if read(k) is not None), None)
        digest('receipt_bytes',child,d['receipt_sha256'],name)
        if child:
            doc = json.loads(child)
            if sha(child) != d['receipt_sha256']:
                for key in ('receipt_label','wp02_candidate_sha','wp02_candidate_branch'):
                    doc.pop(key,None)
                digest('without_annotations',(json.dumps(doc,indent=2)+'\n').encode(),
                       d['receipt_sha256'],name)
            for key, val in [('implementation_seed',doc['seed']['implementation']),
                             ('image_id',doc['image_id']),('read_parallelism_p',doc['read_parallelism_p']),
                             ('legacy_style',doc['storage_style'])]:
                record('join_'+key, d['scientific_inputs'].get(key), val)
    for name, artifact in d.get('artifact_index',{}).items():
        if isinstance(artifact,dict) and artifact.get('sha256'):
            digest('artifact',read(parent/name),artifact['sha256'],name)
    chip = d.get('toolchain',{}).get('chipdb') or {}
    if chip.get('path'):
        record('chip_part',Path(chip['path']).stem,d['device']['part'].split('-')[0])
    if d.get('wp02_cell_meta'):
        check_meta(d['wp02_cell_meta'], intervention)
    for check in d.get('integrity_checks',[]):
        if d.get('terminal_status') == 'qualified':
            record('qualified_check',check.get('ok'),True,check['check'])


def check_gen(meta):
    image, p = meta['image'], meta['p']
    codes = synthetic if intervention else op(images[image],p)
    expected = packed(codes,p)
    for name in ('weight_words.hex',f'weight_words_P{p}.hex'):
        data = read(parent/name)
        if data is not None:
            digest('hex',data,sha(expected),name)
    top = read(parent/f"top_{meta['family']}_P{p}.sv")
    if top:
        claimed = json.loads(read(parent.parent/'implementation_closure.json') or b'{}')
        pin = claimed.get('rtl_commit') or meta.get('source_commit','')
        unit = blob(pin+':fpga/matched_v2/rtl/matched_weight_unit.sv') if re.fullmatch('[0-9a-f]{40}',pin) else None
        default = re.search(rb'int\s+TAG_W\s*=\s*(\d+)',unit or b'')
        override = re.search(rb'\.TAG_W\(\s*(\d+)\s*\)',top)
        bits = int((override or default)[1]) if override or default else None
        for signal in ['req_tag','rsp_tag']:
            width = re.search(rb'\[(\d+):0\] '+signal.encode()+rb';',top)
            record('wrapper_bits',int(width[1])+1 if width else None,bits,signal)
        for key,val in [('P',p), ('DEPTH_WORDS',len(codes)//p),
                        ('ADDR_W',(len(codes)//p-1).bit_length()),('N_TRITS',len(codes))]:
            param = re.search(rb'int '+key.encode()+rb' = (\d+);',top)
            record('wrapper_param',int(param[1]) if param else None,val,key)
    reader = read(parent/f'weight_logic_inferred_P{p}.sv')
    if reader and meta['family']=='logic':
        refs = re.findall(r'\$readmemh\("([^"]+)"',reader.decode())
        banks = []
        for loc in refs:
            record('readmemh_dir',str(Path(loc).parent),meta.get('private_out_dir'))
            banks.append(read(parent/Path(loc).name))
        digest('active_rom',b''.join(banks).upper() if banks and all(banks) else None,sha(expected),image)
    for style in ('p','s'):
        rtl = read(parent/f'weight_init_{style}_P{p}.sv')
        if not rtl:
            continue
        leaves = re.findall(r"LUT6(?:_2)? #\(\.INIT\(64'h(\w+)\)\) u_[ps](\d+)_g(\d+)(?:_p([01]))? ",rtl.decode())
        errors = 0
        for value, lane, group, plane in leaves:
            size = 32 if style=='p' else 64
            start = int(group)*size*p+int(lane)
            stream = codes[start:start+size*p:p]
            bits = sum(((v>>b)&1) << (j+(32*b if style=='p' else 0))
                       for j,v in enumerate(stream) for b in ([int(plane)] if plane else [0,1]))
            errors += bits != int(value,16)
        record('init_'+style+'_leaves',[len(leaves),errors],[512,0])


for (path,oid), branches in versions.items():
    ref = branches[0]
    tree = trees[ref]
    parent = Path(path).parent
    intervention = '/intervention_runs/' in path
    print(json.dumps(dict(path=path,blob=oid,refs=branches,test='inventory')),file=args.out)
    if path.endswith('yosys.log') and 'matched_v2/' in path:
        log = blob(oid)
        record('tag_port_resize',len(re.findall(rb'Resizing cell port .*?\.\w+_tag ',log)),0)
        record('tag8_register',b'rsp_tag[7:0]' in log,False)
    if path.endswith('.sha256'):
        recorded = blob(oid).decode().split()[0]
        if path.endswith('/manifest.sha256'):
            data = json.loads(read(parent/'manifest.json'))
            record('seal_link',data.pop('manifest_sha256'),recorded)
            digest('seal_manifest',canonical(data),recorded,path)
        elif path.endswith('preregistered_manifest.sha256'):
            raw = blob(main+':paper/track_c/preregistered/prospective_v1/manifest.json')
            val = json.loads(raw)['artifact_sha256']['manifest.json'] if 'prospective_preregistered' in path else sha(raw)
            record('prereg_link',val,recorded)
        else:
            digest('sidecar',read(path[:-7]),recorded,path[:-7])
    if not path.endswith('.json'):
        continue
    doc = json.loads(blob(oid))
    if not isinstance(doc,dict):
        continue
    if path=='results/datapath_reeval_v1.json':
        for row in doc['receipts']:
            digest('reeval_link',read(row['path']),row['sha256'],row['path'])
    if path=='results/model_accuracy_s0.json':
        manifest = json.loads(blob(pins[ref]+':'+doc['manifest_path']))
        record('model_manifest_link',manifest.pop('manifest_sha256'),doc['manifest_sha256'])
        manifest.pop('manifest_frozen_at_utc')
        digest('model_manifest',json.dumps(manifest,sort_keys=True).encode(),
               doc['manifest_sha256'],doc['manifest_path'])
        for key,filename in [('model','model.safetensors'),('vocab','vocab.json'),('train_meta','train_meta.json')]:
            source(pins[ref],'model/checkpoint/'+filename,doc['primary_checkpoint'][key+'_sha256'],'checkpoint')
    if path.endswith('/reuse/feasibility_report.json'):
        for family,entry in doc['families'].items():
            review=entry.get('comparison',{}).get('reviewer_verification',{})
            if review.get('fasm',{}).get('ok'):
                record('fasm_patch_nonempty',review['fasm']['patched_init_feature_writes']>0,True,family)
    inputs = doc.get('inputs') or doc.get('manifest')
    if isinstance(inputs,dict):
        for row in inputs.get('files') or []:
            if row and row.get('sha256'):
                source(inputs.get('git_head') or '',row['path'],row['sha256'],'input')
    if doc.get('schema_version')=='taalas-experiment-v2':
        check_receipt(doc)
    if path.endswith('/wp02_synthesis_manifest.json'):
        archived = read(parent/'gen/synthesis_manifest.json')
        if archived:
            digest('manifest_copy',archived,sha(blob(oid)),'gen/synthesis_manifest.json')
        for rel in doc.get('generated',[]):
            record('archived_generated_file',True if read(parent/'gen'/Path(rel).name) else None,True,rel)
    if path.endswith('/status_summary.json'):
        check_status(doc)
    if path.endswith('/cell_meta.json'):
        check_meta(doc, intervention)
        if parent.name=='gen':
            check_gen(doc)
    if 'experiment_receipt_sha256' in doc or 'evidence_sha256' in doc:
        status = json.loads(read(parent/'status_summary.json'))
        if 'experiment_receipt_sha256' in doc:
            record('experiment_link',status['receipt_sha256'],doc['experiment_receipt_sha256'])
        if 'evidence_sha256' in doc:
            digest('evidence_link',read(parent/'status_summary.json'),doc['evidence_sha256'],path)
    if 'implementation_closure_sha256' in doc:
        fields = ['receipt_label','rtl_generator_git_sha','runner_git_sha',
                  'wp04_intervention_manifest_git_sha','constraints_path','constraints_sha256',
                  'openxc7_flake_rev','device','clock_ns','chipdb_sha256']
        digest('closure_digest',canonical({k:doc[k] for k in fields}),
               doc['implementation_closure_sha256'],'BRAM')
        source(doc['rtl_generator_git_sha'],doc['constraints_path'],doc['constraints_sha256'],'xdc')
    closure = doc.get('implementation_closure',doc)
    if isinstance(closure,dict) and closure.get('runner_commit'):
        record('runner_pin',closure['runner_commit'],pins['origin/cursor/fccm-matched-v2-wp03'][:len(closure['runner_commit'])])
    if path.endswith('intervention_manifest.json'):
        for name, item in doc['variants'].items():
            codes = synthetic if name=='rearranged_synthetic' else op(images['T16'],8)
            for rel in item['artifacts'].values():
                raw = rel.endswith('.codes')
                digest('wp04_bytes',read(rel),sha(codes if raw else packed(codes,8)),rel)
                digest('wp04_digest',read(rel),item['scheduled_stream_sha256' if raw else 'packed_words_sha256'],rel)
    if path.endswith('placement_metrics.json'):
        for row in doc['cells'].values():
            rel = 'results/'+row['receipt'].split('/results/')[-1]
            exp = json.loads(read(rel))
            for a,b in [('lut_yosys','lut_cells_yosys'),('slice_lutx_count','slice_lutx'),
                        ('routed_fmax_mhz','routed_fmax_mhz')]:
                record('matrix_'+a,row[a],exp['resources'][b],rel)
    if path.endswith('pre_acceptance_p8_vivado.json'):
        for cell in doc['cells']:
            check_meta(cell,False)
            y = cell['vivado']
            record('vivado_slack',round(1000/(10-y['wns_ns']),2),y['fmax_mhz'],cell['family'])
    if path.endswith('vivado_crosscheck_v1.json'):
        for row in doc['comparisons']:
            for directive,y in row['vivado_place_directives'].items():
                name = '/'.join([row['image_id'],row['storage_realization'],directive])
                if row['storage_realization']=='BRAM':
                    record('vivado_bram_present',bool(y['ramb36_equiv']),True,name)
                if row['storage_realization']=='LUTRAM':
                    record('vivado_memory_present',bool(y['lut_as_memory']),True,name)
                record('vivado_ff_at_least_one_word',y['ff']>=2*row['read_parallelism_p'],True,name)
                record('vivado_slack',round(1000/(10-y['wns_ns']),2),y['fmax_mhz'],name)
            for seed, item in row['openxc7_implementation_seeds'].items():
                src = json.loads(read(item['path']) or b'{}')
                for key in ['image_sha256','configuration_sha256']:
                    record('crosscheck_'+key,item.get(key),src.get(key),item['path'])
                for key, field in [('fmax_mhz','routed_fmax_mhz'),('slice_lutx','slice_lutx'),('ff','ff')]:
                    record('crosscheck_'+key,item.get(key),src.get('resources',{}).get(field),item['path'])
                record('crosscheck_seed',int(seed),src.get('seed',{}).get('implementation'),item['path'])
    if path.endswith('equivalence_exact_path_v1.json'):
        for row in doc['rows']:
            for rel,val in row['generated_source_sha256'].items():
                if rel.startswith('fpga/gen/'):
                    record('exact_generated',regen.get(pins[ref]+'-T16',{}).get(rel),val,rel)
                else:
                    source(pins[ref],rel,val,'exact_rtl')
    if doc.get('schema_version')=='sealed-receipt-manifest-v1':
        for row in doc['receipts']:
            digest('sealed',read(parent/row['path']),row['sha256'],row['path'])
    if doc.get('schema')=='taalas-matched-v2-ext1-population-manifest-v1':
        proj = doc['projection']
        loc = doc['preregistration_row'].get('checkpoint_dir','model/checkpoint')
        mode = doc['preregistration_row'].get('transform')
        if mode == 'global_histogram_preserving_shuffle':
            a = bytearray(images['T16'])
            random.Random(811).shuffle(a)
            codes = bytes(a)
        elif mode == 'zero_dominant_resample':
            a = [0]*12288 + [1]*2048 + [2]*2048
            random.Random(903).shuffle(a)
            codes = bytes(a)
        elif mode == 'op_block_word_repeat':
            motif = op(images['T16'],8)[:32]
            codes = b''.join(motif[i%4*8:i%4*8+8]*16 for i in range(128))
        else:
            codes = projection(pins[ref]+':'+loc+'/model.safetensors',proj['layer'],proj['suffix'])
        for width,row in doc['widths'].items():
            stream = op(codes,row['p'])
            for key, data in [('canonical_logical_trits_sha256',codes),('scheduled_op_codes_sha256',stream),
                              ('packed_words_op_payload_sha256',packed(stream,row['p']))]:
                digest('ext1_'+key,data,row[key],width)
for k,v in sorted(counts.items()):
    print(*k,v,file=sys.stderr)
sys.exit(1 if any(s=='mismatch' for s,t in counts) else 2 if any(s=='unknown' for s,t in counts) else 0)
