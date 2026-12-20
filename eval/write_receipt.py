#!/usr/bin/env python3
"""CLI wrapper: delegates to fpga.p_storage.write_receipt (taalas-experiment-v2)."""

from fpga.p_storage.write_receipt import build_receipt, main  # noqa: F401

__all__ = ["build_receipt", "main"]


if __name__ == "__main__":
    main()