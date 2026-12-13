"""S0 §11.5 golden workload corpus (W10/W26).

Evidence for generated vectors is measured_software (integer Q16.16 reference).
Golden files do not establish measured_board operation.
"""

from __future__ import annotations

import hashlib
import sys
import json
import struct
import zlib
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.fixed import FixedModel, T_MAX
from model.checkpoint_hash import checkpoint_manifest
from model.golden_bind import weights_hex_digest
from model.reference import TinyModel

REPEAT_PHRASE = "once upon a time "
LENGTHS = (1, 4, 17, 32, 64, 128, 159, 160)

PRIMARY_MODEL_SHA256 = (
    "ead5edb40f4f704d510655f600e2a80d580ff67998b0cdf757a75bb3a911f900"
)
PRIMARY_WEIGHTS_HEX_SHA256 = (
    "964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b"
)
PRIMARY_WEIGHTS_HEX_PATH = "fpga/gen/weights.hex"

EVIDENCE = "measured_software"


def n_new_for(length: int, replica: int) -> int:
    if length == 159:
        return 1
    if length == 160:
        return 0
    return (32, 16, 8, 1)[replica]


def prompt_ids_replica(
    model: TinyModel,
    length: int,
    replica: int,
    *,
    avoid: set[tuple[int, ...]] | None = None,
) -> tuple[list[int], int]:
    """Return prompt token ids and collision-resolution offset (0 for r=0).

    S0 §11.5: prompts must be unique after encoding among the corpus entries.
    Internal token repeats are allowed (vocabulary size is 32).
    """
    avoid = avoid or set()
    if replica == 0:
        phrase = REPEAT_PHRASE
        text = (phrase * ((length // len(phrase)) + 1))[:length]
        ids = tuple(model.encode(text))
        if ids in avoid:
            raise ValueError(f"r=0 prompt collides at L={length}")
        return list(ids), 0
    vocab = len(model.itos)
    offset = 0
    while offset < 32 * 32:
        ids = tuple(
            (7 * replica + 5 * t + 3 * t * t + offset) % vocab for t in range(length)
        )
        if ids not in avoid:
            return list(ids), offset
        offset += 1
    raise ValueError(f"could not resolve prompt collision for L={length} r={replica}")


def crc32_logit_stream(logits_q16: list[list[int]]) -> int:
    """CRC-32/ISO-HDLC over little-endian int32 logits in position/lane order."""
    crc = 0xFFFFFFFF
    for row in logits_q16:
        for v in row:
            crc = zlib.crc32(struct.pack("<i", int(v)), crc)
    return crc ^ 0xFFFFFFFF


def sha256_logit_stream(logits_q16: list[list[int]]) -> str:
    h = hashlib.sha256()
    for row in logits_q16:
        for v in row:
            h.update(struct.pack("<i", int(v)))
    return h.hexdigest()


@dataclass
class RequestGolden:
    request_id: str
    prompt_ids: list[int]
    n_new: int
    length: int
    replica: int
    collision_offset: int
    generated_ids: list[int]
    logits_q16: list[list[int]]
    logits_crc32: int
    logits_sha256: str
    processed_positions: int
    logit_comparisons: int
    kv_reset: bool

    def to_dict(self) -> dict[str, Any]:
        return {
            "request_id": self.request_id,
            "length": self.length,
            "replica": self.replica,
            "collision_offset": self.collision_offset,
            "prompt_ids": self.prompt_ids,
            "n_prompt": len(self.prompt_ids),
            "n_new": self.n_new,
            "kv_reset": self.kv_reset,
            "generated_ids": self.generated_ids,
            "logits_q16": self.logits_q16,
            "logits_crc32": self.logits_crc32,
            "logits_sha256": self.logits_sha256,
            "processed_positions": self.processed_positions,
            "logit_comparisons": self.logit_comparisons,
            "evidence": EVIDENCE,
        }


@dataclass
class Session:
    fixed: FixedModel
    cache: list[dict] = field(default_factory=list)
    pos: int = 0

    def reset(self) -> None:
        from model.arch import N_LAYERS

        self.cache = [{"k": [], "v": []} for _ in range(N_LAYERS)]
        self.pos = 0

    def run_request(self, prompt_ids: list[int], n_new: int, *, kv_reset: bool) -> RequestGolden:
        if kv_reset:
            self.reset()
        if len(prompt_ids) + n_new + self.pos > T_MAX:
            raise ValueError(
                f"sequence {self.pos + len(prompt_ids) + n_new} exceeds T_MAX={T_MAX}"
            )
        logits_out: list[list[int]] = []
        ids = list(prompt_ids)
        for tok in prompt_ids:
            logits_out.append(self.fixed.step_logits(tok, self.pos, self.cache))
            self.pos += 1
        for _ in range(n_new):
            nxt = max(range(len(self.fixed.embed)), key=lambda i: logits_out[-1][i])
            ids.append(nxt)
            logits_out.append(self.fixed.step_logits(nxt, self.pos, self.cache))
            self.pos += 1
        gen = ids[len(prompt_ids) :]
        return RequestGolden(
            request_id="",
            prompt_ids=prompt_ids,
            n_new=n_new,
            length=len(prompt_ids),
            replica=-1,
            collision_offset=0,
            generated_ids=gen,
            logits_q16=logits_out,
            logits_crc32=crc32_logit_stream(logits_out),
            logits_sha256=sha256_logit_stream(logits_out),
            processed_positions=len(logits_out),
            logit_comparisons=len(logits_out) * 32,
            kv_reset=kv_reset,
        )


def build_prescribed_corpus(model: TinyModel, fixed: FixedModel) -> list[RequestGolden]:
    out: list[RequestGolden] = []
    seen: set[tuple[int, ...]] = set()
    for length in LENGTHS:
        for replica in range(4):
            prompt_ids, offset = prompt_ids_replica(
                model, length, replica, avoid=seen
            )
            seen.add(tuple(prompt_ids))
            n_new = n_new_for(length, replica)
            session = Session(fixed)
            g = session.run_request(prompt_ids, n_new, kv_reset=True)
            g.request_id = f"L{length}_r{replica}"
            g.length = length
            g.replica = replica
            g.collision_offset = offset
            out.append(g)
    return out


def corpus_coverage_stats(requests: list[RequestGolden]) -> dict[str, int]:
    pos = sum(r.processed_positions for r in requests)
    comps = sum(r.logit_comparisons for r in requests)
    return {
        "processed_positions": pos,
        "logit_comparisons": comps,
        "request_count": len(requests),
    }


def build_sequence_scenarios(model: TinyModel, fixed: FixedModel) -> list[dict[str, Any]]:
    """Additional §11.5 regressions (multi-request, KV continue)."""
    scenarios: list[dict[str, Any]] = []

    def pack(name: str, steps: list[tuple[list[int], int, bool]]) -> None:
        session = Session(fixed)
        reqs: list[dict[str, Any]] = []
        for i, (prompt_ids, n_new, kv_reset) in enumerate(steps):
            g = session.run_request(prompt_ids, n_new, kv_reset=kv_reset)
            g.request_id = f"{name}_step{i}"
            reqs.append(g.to_dict())
        scenarios.append({"scenario_id": name, "requests": reqs, "evidence": EVIDENCE})

    primary_17, _ = prompt_ids_replica(model, 17, 0)
    pack("primary_17p0_regression", [(primary_17, 0, True)])

    p4, _ = prompt_ids_replica(model, 4, 0)
    pack(
        "repeated_prompt_changed_n_new",
        [(p4, 2, True), (p4, 5, False)],
    )

    long64, _ = prompt_ids_replica(model, 64, 0)
    short4, _ = prompt_ids_replica(model, 4, 2)
    pack("long_to_short_no_reset", [(long64, 1, True), (short4, 1, False)])

    pack("short_to_long_no_reset", [(short4, 1, True), (long64, 1, False)])

    alt, _ = prompt_ids_replica(model, 8, 3)
    pack("new_prompt_after_generation", [(p4, 3, True), (alt, 2, False)])

    b159, _ = prompt_ids_replica(model, 159, 0)
    b160, _ = prompt_ids_replica(model, 160, 0)
    # Per-request KV reset keeps each UART frame within T_MAX=160; frames are back-to-back.
    pack("back_to_back_159p1_160p0", [(b159, 1, True), (b160, 0, True)])

    return scenarios


def bind_primary_payload(extra: dict[str, Any]) -> dict[str, Any]:
    ckpt = ROOT / "model" / "checkpoint"
    weights = ROOT / PRIMARY_WEIGHTS_HEX_PATH
    digest = weights_hex_digest(weights)
    base: dict[str, Any] = {
        "spec": "S0.2-reconciled",
        "section": "11.5",
        "evidence": EVIDENCE,
        "checkpoint": checkpoint_manifest(ckpt),
        "weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
        "weights_hex_path": PRIMARY_WEIGHTS_HEX_PATH,
        "fixed_point_revision": "fpga/fixed.py",
    }
    if digest is not None:
        base["weights_hex_sha256_observed"] = digest
    base.update(extra)
    return base


def is_frozen_primary_checkpoint(ckpt_dir: Path | None = None) -> bool:
    ckpt = ckpt_dir or (ROOT / "model" / "checkpoint")
    man = checkpoint_manifest(ckpt)
    return man.get("model_sha256") == PRIMARY_MODEL_SHA256


def generate_s0_corpus(ckpt_dir: Path | None = None) -> dict[str, Any]:
    ckpt = ckpt_dir or (ROOT / "model" / "checkpoint")
    man = checkpoint_manifest(ckpt)
    if man.get("model_sha256") != PRIMARY_MODEL_SHA256:
        raise SystemExit(
            f"checkpoint model_sha256 {man.get('model_sha256')!r} != anchor {PRIMARY_MODEL_SHA256}"
        )
    model = TinyModel.from_checkpoint(ckpt)
    fixed = FixedModel(model)
    prescribed = build_prescribed_corpus(model, fixed)
    stats = corpus_coverage_stats(prescribed)
    if stats["processed_positions"] != 2606 or stats["logit_comparisons"] != 83392:
        raise SystemExit(
            f"S0 corpus count mismatch: {stats} (expected 2606 positions, 83392 comparisons)"
        )
    sequences = build_sequence_scenarios(model, fixed)
    manifest = bind_primary_payload(
        {
            "prescribed_requests": [r.to_dict() for r in prescribed],
            "coverage": stats,
            "sequence_scenarios": sequences,
            "expected_primary_model_sha256": PRIMARY_MODEL_SHA256,
        }
    )
    return manifest


def write_s0_corpus(path: Path | None = None) -> Path | None:
    """Write corpus only for the immutable primary checkpoint (see frozen-checkpoint CI)."""
    if not is_frozen_primary_checkpoint():
        print("skip s0_corpus: model/checkpoint is not the frozen primary anchor")
        return None
    path = path or (ROOT / "fpga" / "test_vectors" / "s0_corpus.json")
    payload = generate_s0_corpus()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2) + "\n")
    return path


if __name__ == "__main__":
    dest = write_s0_corpus()
    if dest is None:
        raise SystemExit(1)
    stats = json.loads(dest.read_text())["coverage"]
    print("wrote", dest, stats)