#!/usr/bin/env python3
"""Unit tests for tools/azure_burst/farm.py (no Azure calls)."""
import json, sys, tempfile, unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import farm  # noqa: E402


class FarmTest(unittest.TestCase):
    def test_slots_memory_safe(self):
        self.assertEqual(farm.slots_for("d16", 9), 6)   # 6 x 9 GiB + 6 GiB reserve <= 64 GiB
        self.assertEqual(farm.slots_for("d16", 12), 4)

    def test_pack_respects_budget(self):
        jobs = [farm.Job(f"j{i}", "true", est_min=30) for i in range(40)]
        batches, too_big, slots = farm.pack_batches(jobs, "d16", 240, 150)
        self.assertFalse(too_big)
        for b in batches:
            self.assertLessEqual(farm.lpt_makespan([j.est_min for j in b], slots), 150)
        self.assertEqual(sum(len(b) for b in batches), 40)
        _, too_big, _ = farm.pack_batches([farm.Job("route", "x", est_min=1800)], "d16", 480, 600)
        self.assertEqual([j.id for j in too_big], ["route"])

    def test_spot_only_command(self):
        cmd = farm.burst_cmd("d16", 240, "/tmp/b.tgz", Path("/tmp/batch.jsonl"), Path("/tmp/o"), 6, "openxc7")
        self.assertIn("--spot", cmd)
        self.assertEqual(cmd[cmd.index("-r") + 1], "centralindia")
        self.assertNotIn("--no-spot", cmd)
        with self.assertRaises(ValueError):
            farm.burst_cmd("d16", 481, "b", Path("b"), Path("o"), 6, "openxc7")

    def test_eviction_never_counted_and_retried(self):
        with tempfile.TemporaryDirectory() as d:
            st = Path(d); j = farm.Job("a", "true")
            farm.record(st, j, {"exit_code": None, "failure_class": "spot_eviction"})
            self.assertIsNone(farm.final_receipt(st, "a"))
            self.assertEqual([x.id for x in farm.pending([j], st, 3)], ["a"])
            farm.record(st, j, {"exit_code": 0, "failure_class": None, "result_label": "nextpnr-timed"})
            r = farm.final_receipt(st, "a")
            self.assertTrue(r["counted_as_result"]); self.assertEqual(r["attempt"], 2)
            self.assertEqual(farm.pending([j], st, 3), [])
            farm.record(st, j, {"exit_code": 0, "failure_class": None})  # idempotent: final receipt kept
            self.assertEqual(farm.final_receipt(st, "a")["attempt"], 2)

    def test_failure_receipt_is_final_but_not_a_result(self):
        with tempfile.TemporaryDirectory() as d:
            st = Path(d); j = farm.Job("b", "false")
            farm.record(st, j, {"exit_code": 152, "failure_class": "memcap_kill"})
            r = farm.final_receipt(st, "b")
            self.assertFalse(r["counted_as_result"])
            self.assertEqual(farm.pending([j], st, 3), [])

    def test_load_jobs_rejects_bad_ids(self):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "j.jsonl"
            p.write_text(json.dumps({"id": "../x", "cmd": "true"}) + "\n")
            with self.assertRaises(ValueError):
                farm.load_jobs(str(p))


if __name__ == "__main__":
    unittest.main()
