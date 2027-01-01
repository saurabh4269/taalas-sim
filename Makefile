PYTHON := $(shell if [ -x .venv/bin/python ]; then echo .venv/bin/python; else echo python3; fi)

# artifact-quick includes eval/test_box_queue.py (lat1 anchors track chip_core FSM).
.PHONY: train test compile sim estimate estimate-bitnet compile-bitnet physical fpga-test all-light box paper paper-figs track-c-pipeline hier efficiency scaling storage-model reproduce lint-paper artifact-quick artifact-full archive-manifest anon-export anon-export-scan anon-export-repro

# ROM abutment from measured JSON. Not a place-and-route.
# python3, not the venv: matplotlib is the system package.
hier:
	python3 physical/hier_report.py

# RTL cycles times OpenROAD power. python3, not the venv: matplotlib.
efficiency:
	python3 eval/efficiency.py

# Open-tool points from results/. Does not place or route.
scaling:
	python3 eval/scaling.py

# Analytical LUT/BRAM vs P model → results/storage_model.json
storage-model:
	python3 eval/storage_model.py

# Figures under paper/figs from results/*.json (honesty marker styles).
paper-figs: storage-model
	python3 paper/figs/paper_pipeline.py

# Fail if paper/*.tex numbers lack evidence labels (eval/lint_paper_numbers.py).
lint-paper:
	python3 eval/lint_paper_numbers.py

lint-track-c-manifest: track-c-pipeline
	python3 eval/lint_track_c_manifest.py

prospective-v1-seal:
	PYTHONPATH=. python3 -m eval.track_c.prospective_v1

prospective-v1-verify:
	PYTHONPATH=. python3 eval/track_c/verify_prospective_v1.py

prospective-v1-score:
	PYTHONPATH=. python3 eval/score_prospective_v1.py

geometry-reuse-v1-prereg:
	PYTHONPATH=. python3 eval/score_geometry_reuse_v1.py --write-preregistration

geometry-reuse-v1-score:
	PYTHONPATH=. python3 eval/score_geometry_reuse_v1.py

geometry-reuse-corrected-protocol:
	PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py --write-protocol

geometry-reuse-corrected-predictions-draft:
	PYTHONPATH=. python3 eval/matched_v2/prospective/prepare_predictions_draft.py

geometry-reuse-corrected-predictions:
	PYTHONPATH=. python3 eval/matched_v2/prospective/build_predictions_seal.py --finalize-draft

geometry-reuse-corrected-target-sweep:
	bash fpga/matched_v2/runner/run_geometry_reuse_corrected_bound_sweep.sh

geometry-reuse-corrected-score:
	PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py

# FCCM double-blind export (local artifact only; see tools/make_anon_export.sh).
anon-export:
	bash tools/make_anon_export.sh

anon-export-scan:
	python3 tools/scan_anon_leaks.py $(or $(DEST),../taalas-sim-anon-export) --allowlist tools/anon_scan_allowlist.txt

anon-export-repro:
	bash tools/verify_anon_export_repro.sh $(or $(DEST),../taalas-sim-anon-export)

datapath-reeval:
	PYTHONPATH=. python3 eval/datapath_reeval.py

prospective-v1-score-sensitivity-initfix:
	PYTHONPATH=. python3 eval/score_prospective_v1_sensitivity.py

t16-t32-datapath-sensitivity-initfix:
	PYTHONPATH=. python3 eval/score_t16_t32_datapath_sensitivity.py

# Track C model, tables, and FCCM figures (paper/track_c/generated/).
track-c-pipeline:
	PYTHONPATH=. python3 -m eval.track_c.pipeline

# IEEEtran preprint. Needs pdflatex, bibtex, and python3-matplotlib.
paper: paper-figs lint-paper
	$(MAKE) -C paper

train:
	$(PYTHON) model/train.py --out runs/train_make/checkpoint

train-real:
	$(PYTHON) model/train_real.py --sparse-steps 2500 --out runs/train_make/checkpoint
	$(PYTHON) model/plot_training.py

train-regression:
	$(PYTHON) model/train.py --out model/checkpoint_regression --steps 300

metrics:
	$(PYTHON) model/metrics.py

test:
	$(PYTHON) model/test_reference.py
	$(PYTHON) model/test_held_out_split.py
	$(PYTHON) model/test_s0_evaluation.py
	$(PYTHON) model/test_logit_agreement.py
	$(PYTHON) physical/test_hier.py
	$(PYTHON) eval/test_efficiency.py
	$(PYTHON) eval/test_scaling.py
	$(PYTHON) eval/test_pack_study.py
	$(PYTHON) eval/test_box_queue.py
	$(PYTHON) eval/test_attribute.py
	$(PYTHON) eval/test_pack_factorial_analysis.py
	$(PYTHON) eval/test_storage_model.py
	$(PYTHON) eval/test_receipts.py
	$(PYTHON) eval/test_clock_manifest.py
	$(PYTHON) eval/test_synthesis_provenance.py
	$(PYTHON) eval/test_physical_census.py
	$(PYTHON) eval/test_experiment_receipt_integrity.py
	$(PYTHON) eval/test_track_c.py
	$(PYTHON) eval/test_geometry_invariance.py
	$(PYTHON) eval/test_seed_replication.py
	$(PYTHON) eval/test_t16_p64_paired_replication.py
	$(PYTHON) eval/test_frozen_calibration_pool.py
	$(PYTHON) eval/test_rom_integrity.py
	$(PYTHON) eval/test_host_uart_mock.py
	$(PYTHON) eval/test_bank_local_sel.py
	$(PYTHON) eval/test_init_decode.py
	$(PYTHON) eval/test_p_storage_reference.py
	$(PYTHON) eval/test_ooc_datapath.py
	$(PYTHON) eval/test_explicit_init.py
	$(PYTHON) eval/test_weight_storage_p.py
	$(PYTHON) eval/test_e04_streaming.py
	$(PYTHON) eval/test_s0_images.py
	$(PYTHON) eval/test_t16_consumer.py
	$(PYTHON) eval/test_s0_oracle.py
	$(PYTHON) eval/test_s0_mutations.py
	$(PYTHON) eval/test_s0_vivado.py
	$(PYTHON) eval/test_vivado_crosscheck.py
	$(PYTHON) eval/test_protocol_v2.py
	$(PYTHON) eval/test_nexys_board_constraints.py
	$(PYTHON) eval/test_nexys_fallback.py
	$(PYTHON) fpga/test_protocol_v2_uart.py
	$(PYTHON) eval/test_proj_op.py
	$(PYTHON) eval/test_proj_op_sim.py
	PYTHONPATH=. $(PYTHON) fpga/matched_v2/generator/test_emit_ooc_tagw.py

compile:
	$(PYTHON) compile/compile_tiny.py

sim:
	$(PYTHON) sim/run_sim.py

estimate:
	$(PYTHON) compile/estimate_tiny.py

estimate-bitnet:
	$(PYTHON) compile/estimate_bitnet.py

compile-bitnet:
	$(PYTHON) compile/compile_bitnet_block.py

physical:
	bash physical/run_box.sh

# Verilator of the FPGA top and the pipelined controllers. Needs make compile
# (the mask-ROM bundle). Not part of `make test`.
fpga-test:
	$(PYTHON) fpga/test_q16.py
	$(PYTHON) fpga/test_pipe.py
	$(PYTHON) fpga/test_chip.py

# Training, compile, bit-exact sim, and the tiny-model estimate.
all-light: test train compile sim estimate

# Python checks only. Does not start Yosys, nextpnr, or OpenROAD.
reproduce: test
	@echo "EDA flows are not in this target. See docs/ARTIFACT.md."

# ACM artifact evaluation: fast path with receipts (<1 h laptop). Needs Verilator.
# Includes eval/test_box_queue.py (Nexys top must keep CLKS_PER_BIT(217) literal).
artifact-quick:
	$(PYTHON) scripts/artifact_quick.py
	$(PYTHON) scripts/test_lut_trit.py

# Heavy box runs from docs/box-run-queue.md (plan only unless ARTIFACT_FULL_RUN=id).
artifact-full:
	$(PYTHON) scripts/artifact_full.py --list
	@if [ -n "$(ARTIFACT_FULL_RUN)" ]; then $(PYTHON) scripts/artifact_full.py --run "$(ARTIFACT_FULL_RUN)"; fi

archive-manifest:
	$(PYTHON) scripts/archive_manifest.py --write results/archive_manifest.json

# The EDA box: everything above, the 2B block, and place-and-route.
box: all-light estimate-bitnet compile-bitnet physical
