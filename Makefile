PYTHON := $(shell if [ -x .venv/bin/python ]; then echo .venv/bin/python; else echo python3; fi)

.PHONY: train test compile sim estimate estimate-bitnet compile-bitnet physical all-light box

train:
	$(PYTHON) model/train.py

test:
	$(PYTHON) model/test_reference.py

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

# Training, compile, bit-exact sim, and the tiny-model estimate.
all-light: test train compile sim estimate

# The EDA box: everything above, the 2B block, and place-and-route.
box: all-light estimate-bitnet compile-bitnet physical
