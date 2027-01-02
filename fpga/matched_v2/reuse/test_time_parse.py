#!/usr/bin/env python3
import tempfile
import unittest
from pathlib import Path

from fpga.matched_v2.reuse.time_parse import parse_time_verbose


class TimeParseTests(unittest.TestCase):
    def test_fractional_seconds(self) -> None:
        with tempfile.NamedTemporaryFile(mode="w", suffix=".time", delete=False) as tmp:
            tmp.write(
                "Elapsed (wall clock) time (h:mm:ss or m:ss): 1:23.456\n"
                "Maximum resident set size (kbytes): 2269014\n"
            )
            path = Path(tmp.name)
        out = parse_time_verbose(path)
        self.assertEqual(out["wall_s"], 83.456)
        self.assertEqual(out["peak_rss_kib"], 2269014)
        path.unlink(missing_ok=True)


if __name__ == "__main__":
    unittest.main()