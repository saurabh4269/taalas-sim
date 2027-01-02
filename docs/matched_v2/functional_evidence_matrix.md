# Functional evidence matrix (Task A patched impl sim)

Source: `results/matched_v2/reuse/committed/patched_implementation_sim.json` — labels **simulated** unless noted measured_eda.

## MAC vs scoreboard (negative DUT cosim)

mac_mismatches: per-response check that DUT partial MAC lanes match the partial ops implied by the DUT-reported trit_word and the driven activation (internal RTL consistency). scoreboard_mismatches: golden B2Q contract — DUT trit_word must equal the checkpoint coefficient word for that transaction; also ordering, activation alignment, fatal/error responses.

PR #207 verified-update negatives compared MAC against golden checkpoint weights or used EDA FASM literals that perturbed decode with large trit_mm; Task A patched-impl cosim (ADR-165) keeps MAC self-consistent and requires scoreboard payload mismatch (or MAC/fatal) to prove the corrupted storage was loaded into the DUT.

| family | P | ex_mac_mm | stall cal (3-arm) | flip mac/sb/pass | swap eda / corr_tri / mac/sb/pass | unpatched mac/sb/pass | overall |
|--------|--:|----------:|-------------------|------------------|--------------------------------|-----------------------|---------|
| bram | 8 | 0 | pass/pass/pass | 0/1/True | not_applicable / 2 / 0/2/True | 0/512/True | **pass** |
| bram | 64 | 0 | pass/pass/pass | 0/1/True | not_applicable / 2 / 0/2/True | 0/256/True | **pass** |
| init_p | 8 | 0 | pass/pass/pass | 0/1/True | pass / 36 / 0/2/True | 0/512/True | **pass** |
| init_p | 64 | 0 | pass/pass/pass | 0/1/True | pass / 40 / 0/2/True | 0/256/True | **pass** |
| init_s | 8 | 0 | pass/pass/pass | 0/1/True | not_applicable / 2 / 0/2/True | 0/512/True | **pass** |
| init_s | 64 | 0 | pass/pass/pass | 0/1/True | not_applicable / 2 / 0/2/True | 0/256/True | **pass** |
| lutram | 8 | 0 | pass/pass/pass | 0/1/True | pass / 58 / 0/2/True | 0/512/True | **pass** |
| lutram | 64 | 0 | pass/pass/pass | 0/1/True | pass / 46 / 0/2/True | 0/256/True | **pass** |

swap `corr_tri` = trit_mismatch_16384 of applied DUT corruption; 
