# WP11 fix_candidate matrix (1266d14) — placement vs a270789

**Label:** fix_candidate (WP02 1266d14). Parent 8095c4c; branch codex/wp02-init-rom-replay. Compare baseline: wp02_preaccept @ a270789.

## T16 vs PR16 (same seed): BEL / PIP / FASM / fmax

bram s7: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
bram s13: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
bram s29: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
lutram s7: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
lutram s13: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
lutram s29: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
init_p s7: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
init_p s13: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
init_p s29: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
init_s s7: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
init_s s13: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
init_s s29: BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(PR16−T16)=0.0
logic s7: BEL J=0.2798 PIP J=0.0704 non-INIT FASM symdiff=65891 Δfmax(PR16−T16)=-4.329999999999984
logic s13: BEL J=0.3030 PIP J=0.0762 non-INIT FASM symdiff=64214 Δfmax(PR16−T16)=8.019999999999982
logic s29: BEL J=0.2989 PIP J=0.0766 non-INIT FASM symdiff=64338 Δfmax(PR16−T16)=4.450000000000017

## Per-cell delta vs baseline matrix (a270789)

PR16 bram s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 bram s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 bram s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 init_p s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 init_p s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 init_p s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 init_s s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 init_s s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 init_s s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 logic s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 logic s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 logic s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 lutram s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 lutram s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
PR16 lutram s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 bram s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 bram s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 bram s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 init_p s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 init_p s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 init_p s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 init_s s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 init_s s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 init_s s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 logic s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 logic s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 logic s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 lutram s7: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 lutram s13: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0
T16 lutram s29: vs a270789 BEL J=1.0000 PIP J=1.0000 non-INIT FASM symdiff=0 Δfmax(new−base)=0.0

Machine-readable: `results/matched_v2/device_replication/runs/wp02_fix_1266d14/placement_metrics.json`.
