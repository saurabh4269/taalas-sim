#!/usr/bin/env python3
"""The box queue is scripts and docs. This test does not start EDA."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "fpga"))

from box_queue.bel import counts  # noqa: E402
from box_queue.lat1 import transform  # noqa: E402
from box_queue.route_log import parse  # noqa: E402
from box_queue.steps import STEPS, command  # noqa: E402
from fpga.gen_rom import bram_sv, matrix_real, matrix_rolled  # noqa: E402


def _run(args: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        args, cwd=ROOT, check=False, capture_output=True, text=True, timeout=20
    )


def main() -> None:
    base = ["0" * 32 for _ in range(64)]
    other = ["+" * 32] + ["0" * 32 for _ in range(63)]
    chunks = {(ir, ic): (other if (ir, ic) == (0, 1) else list(base)) for ir in range(2) for ic in range(8)}
    rolled = matrix_rolled(2, 8, chunks[(0, 0)])
    real = matrix_real(2, 8, chunks)
    assert rolled[0] == "0" * 256
    assert real[0].startswith("0" * 32 + "+" * 32)
    assert real != rolled

    text = bram_sv(["+0", "-0"])
    # Column 0 is +. Bit 0 is the rightmost digit, and a pull is 0, so the literal is 2'b10.
    assert "mem_p[0] = 2'b10;" in text
    assert "mem_p[1] = 2'b11;" in text
    assert "rom_style = \"block\"" in text
    assert "row_q <=" in text

    core = transform((ROOT / "fpga/rtl/chip_core.sv").read_text())
    assert "S_MVM_LAT" in core
    assert ".clk(clk), .macro_i(macro_i)" in core
    assert core.count("S_MVM: begin") == 1

    ids = [row["id"] for row in STEPS]
    assert ids[:8] == [
        "L1_base_place", "L1_base_route",
        "L2_base_place", "L2_base_route",
        "L3_base_place", "L3_base_route",
        "L4_base_place", "L4_base_route",
    ]
    knobs = {row["knob"] for row in STEPS}
    assert knobs >= {"baseline", "layers", "clock", "router", "placer", "delay-matrix"}
    for row in STEPS:
        cmd = command(row)
        assert "FPGA_RUN=full" not in cmd
        assert "runs/fpga/full" not in cmd
        assert row["fpga_run"].startswith("boxq_")

    log = parse(
        "Info: Router2 iteration 1, 12.5s elapsed\n"
        "Info: 1,024 wires overused\n"
        "Info: net-class CLK: 3\n"
        "Info: From core.clk to acc_reg.D\n"
    )
    assert log["iterations"] == [{"iteration": 1, "seconds": 12.5, "overused_wires": 1024}]
    assert log["critical_path_from"] == "core.clk"
    assert log["net_class"][0]["net_class"] == "CLK"

    design = {
        "modules": {
            "top": {
                "cells": {
                    "a": {"type": "LUT6_2", "attributes": {"NEXTPNR_BEL": "SLICE_X1Y2/A6LUT"}},
                    "b": {"type": "LUT6_2", "attributes": {"NEXTPNR_BEL": "SLICE_X1Y2/A5LUT"}},
                }
            }
        }
    }
    got = counts(design)
    assert got["lut6_2_cells"] == 2
    assert got["sites_with_both_5_and_6"] == 1
    assert got["unique_slice_sites"] == 1
    empty = counts({"modules": {"top": {"cells": {"a": {"type": "LUT6_2", "attributes": {}}}}}})
    assert empty["unique_slice_sites"] is None

    board = (ROOT / "fpga/rtl/chip_top_fpga_board.sv").read_text()
    assert ".clk(core_clk)" in board
    assert "CLKS_PER_BIT(195)" in board
    assert "board_clk)" not in board.split("u_core")[1]
    xdc = (ROOT / "fpga/constraints/chip_board.xdc").read_text()
    assert "create_clock -period 11.111" in xdc
    assert "create_generated_clock" in xdc
    assert "divide_by 4" in xdc
    uart = (ROOT / "fpga/rtl/uart_axis.sv").read_text()
    assert "n_out_vecs" in uart and "transaction_idle" in uart
    nexys = (ROOT / "fpga/rtl/chip_top_nexys_video.sv").read_text()
    assert "chip_top_nexys_video" in nexys and "CLKS_PER_BIT(UART_CPB)" in nexys

    listed = _run(["sh", "fpga/box_queue/run_layers.sh", "list"])
    assert listed.returncode == 0, listed.stderr
    assert "L1_base_place" in listed.stdout and "L1_matrix_all" in listed.stdout
    artix = _run(["sh", "fpga/box_queue/run_artix_rom.sh", "list"])
    assert artix.returncode == 0 and "lut place" in artix.stdout and "bram route" in artix.stdout
    pack = _run(["sh", "fpga/box_queue/run_pack_matrix.sh", "list"])
    assert pack.returncode == 0
    assert "weightless_seq" in pack.stdout and "rom_literal" in pack.stdout
    assert "banklocal_seq_vcc" in pack.stdout
    spec = (ROOT / "docs" / "specs" / "pack-factorial.md").read_text()
    assert "pack_receipt.py" in spec
    receipt = (ROOT / "fpga" / "box_queue" / "pack_receipt.py").read_text()
    assert "attribute_file" in receipt
    ecp5 = _run(["sh", "fpga/box_queue/run_ecp5_gate.sh", "list"])
    assert ecp5.returncode == 0 and "real" in ecp5.stdout and "bram" in ecp5.stdout
    probe = _run(["sh", "physical/run_slice_probe.sh", "list"])
    assert probe.returncode == 0 and probe.stdout.strip() == "slice"

    queue = (ROOT / "docs/box-run-queue.md").read_text()
    for needle in (
        "run_artix_rom.sh lut place",
        "run_pack_matrix.sh seq_vcc",
        "run_layers.sh L1_base_place",
        "run_ecp5_gate.sh real",
        "run_board.sh place",
        "run_nexys_video.sh place",
        "parse_bel.py",
        "run_slice_probe.sh slice",
        "runs/fpga/full",
    ):
        assert needle in queue, needle
    assert "manifest" in queue
    assert "QUEUE_UNTIL=pack" in queue
    assert "run_after_pid.sh" in queue
    nexys_sh = (ROOT / "fpga/box_queue/run_nexys_video.sh").read_text()
    assert "synth_xilinx -top chip_top_nexys_video -family xc7 -run begin:map_luts" in nexys_sh
    assert "abc -lut 6" in nexys_sh
    assert "-D LUT_WIDTH=6" in nexys_sh
    assert "Executing ABC9" not in nexys_sh
    assert "NEXYS_MEMCAP_KIB" in nexys_sh
    assert "nexys_synth.inc.sh" in nexys_sh
    assert "xilinx_libs.sh" in nexys_sh
    assert "CELLS_XTRA" in nexys_sh
    inc = (ROOT / "fpga/nexys_synth.inc.sh").read_text()
    assert "taalas_protocol_v2.sv" in inc and "nexys_clk_shell.sv" in inc
    assert "12582912" in (ROOT / "fpga/box_queue/run_reset_queue.sh").read_text()
    after = (ROOT / "fpga/box_queue/run_after_pid.sh").read_text()
    assert "pgrep -x yosys" in after
    assert (ROOT / "fpga/box_queue/fixtures/tiny_nexys_rom.sv").is_file()

    xdc484 = (ROOT / "fpga/constraints/chip_sbg484.xdc").read_text()
    assert "PACKAGE_PIN R4" in xdc484 and "PACKAGE_PIN G4" in xdc484
    assert "PACKAGE_PIN V18" in xdc484 and "PACKAGE_PIN AA19" in xdc484
    assert "PACKAGE_PIN U19" not in xdc484
    pack_sh = (ROOT / "fpga/box_queue/run_pack_matrix.sh").read_text()
    assert "chip_sbg484.xdc" in pack_sh
    assert "xc7a200tfbg676-1/package_pins.csv" not in pack_sh
    assert "--package-csv" in pack_sh
    queue_sh = (ROOT / "fpga/box_queue/run_reset_queue.sh").read_text()
    assert "QUEUE_UNTIL" in queue_sh and "p_sweep_env.sh" in queue_sh
    stor_sh = (ROOT / "fpga/box_queue/run_storage_width.sh").read_text()
    assert "p_sweep_env.sh" in stor_sh

    env_sh = ROOT / "fpga/box_queue/p_sweep_env.sh"
    leaked = _run(["bash", "-c", f"export P_SWEEP=1; . {env_sh}; printf '%s' \"$P_SWEEP\""])
    assert leaked.returncode == 0, leaked.stderr
    assert leaked.stdout == "1 8 32 64 128", leaked.stdout
    forced = _run([
        "bash",
        "-c",
        f"export P_SWEEP_FORCE=1 P_SWEEP='8 32 64 128'; . {env_sh}; printf '%s' \"$P_SWEEP\"",
    ])
    assert forced.returncode == 0, forced.stderr
    assert forced.stdout == "8 32 64 128", forced.stdout

    import tempfile
    from box_queue.write_xdc import package_csv_for_chipdb, io_pins_from_csv, write_xdc, ports_from_json

    with tempfile.TemporaryDirectory() as td:
        td = Path(td)
        sbg = td / "artix7" / "xc7a200tsbg484-1"
        fbg = td / "artix7" / "xc7a200tfbg676-1"
        sbg.mkdir(parents=True)
        fbg.mkdir(parents=True)
        (sbg / "package_pins.csv").write_text(
            "pin,bank,site,tile,pin_function\n"
            "R4,34,IOB_X0Y0,RIOB33,IO_L13P_T2_MRCC_34\n"
            "A1,35,IOB_X1Y197,RIOB33,IO_L1N_T0_AD4N_35\n"
            "V18,14,IOB_X0Y1,RIOB33,IO_L14P_T2_SRCC_14\n"
            "A22,16,IOB_X0Y0,RIOB33,MGTPTXN0_216\n"
        )
        (fbg / "package_pins.csv").write_text(
            "pin,bank,site,tile,pin_function\n"
            "A22,16,IOB_X0Y0,RIOB33,IO_L17N_T2_16\n"
            "U19,13,IOB_X0Y1,RIOB33,IO_L17N_T2_13\n"
        )
        csv = package_csv_for_chipdb(td / "xc7a200tsbg484.bin", td)
        assert csv == sbg / "package_pins.csv"
        pins = io_pins_from_csv(csv)
        assert pins == ["R4", "A1", "V18"]
        assert "A22" not in pins and "U19" not in pins
        chip = td / "tiny.json"
        chip.write_text(
            '{"modules":{"top":{"ports":{"clk":{"bits":[0]},"bus":{"bits":[1,2]}}}}}'
        )
        dest = td / "pins.xdc"
        write_xdc(ports_from_json(chip, "top"), pins, dest)
        text = dest.read_text()
        assert "PACKAGE_PIN R4" in text and "get_ports {clk}" in text
        assert "PACKAGE_PIN A1" in text and "U19" not in text and "A22" not in text

    guard = (ROOT / "fpga/box_queue/guard.sh").read_text()
    assert "runs/fpga/full" in guard
    print("box-queue checks passed")


if __name__ == "__main__":
    main()
