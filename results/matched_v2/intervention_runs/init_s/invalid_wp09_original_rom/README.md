# Invalid WP09 receipts (pre-2027-01-01 gate fix)

Archived before `loaded_memory_sha256` / control-reference gate (`post_synth_gates.py`).
Prior `treatment_ne_control_digest` compared `op_stream_digest` to `word_digest`, not treatment vs control ROM bytes.

Do not cite for WP09 evidence.