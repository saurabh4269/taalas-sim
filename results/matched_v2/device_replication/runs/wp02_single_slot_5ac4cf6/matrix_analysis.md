# WP11 single_slot_candidate (5ac4cf6) vs a270789

**Label:** single_slot_candidate (WP02 5ac4cf6). OOC wrapper TAG_W=16 explicit (coordinator emit_ooc).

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
logic s7: BEL J=0.3339 PIP J=0.0789 non-INIT FASM symdiff=62041 Δfmax(PR16−T16)=-11.370000000000005
logic s13: BEL J=0.2852 PIP J=0.0741 non-INIT FASM symdiff=64942 Δfmax(PR16−T16)=-6.630000000000024
logic s29: BEL J=0.3022 PIP J=0.0752 non-INIT FASM symdiff=64031 Δfmax(PR16−T16)=-29.319999999999993

## Per-cell delta vs baseline matrix (a270789)

PR16 bram s7: vs a270789 BEL J=0.2974 PIP J=0.1087 non-INIT FASM symdiff=39665 Δfmax(new−base)=33.31999999999999
PR16 bram s13: vs a270789 BEL J=0.3107 PIP J=0.1119 non-INIT FASM symdiff=39095 Δfmax(new−base)=7.090000000000003
PR16 bram s29: vs a270789 BEL J=0.1473 PIP J=0.0807 non-INIT FASM symdiff=45950 Δfmax(new−base)=-21.95999999999998
PR16 init_p s7: vs a270789 BEL J=0.2481 PIP J=0.0751 non-INIT FASM symdiff=68973 Δfmax(new−base)=-6.140000000000015
PR16 init_p s13: vs a270789 BEL J=0.2748 PIP J=0.0855 non-INIT FASM symdiff=66653 Δfmax(new−base)=-2.8499999999999943
PR16 init_p s29: vs a270789 BEL J=0.2827 PIP J=0.0823 non-INIT FASM symdiff=66357 Δfmax(new−base)=0.17000000000001592
PR16 init_s s7: vs a270789 BEL J=0.3171 PIP J=0.0858 non-INIT FASM symdiff=56524 Δfmax(new−base)=13.329999999999984
PR16 init_s s13: vs a270789 BEL J=0.2565 PIP J=0.0729 non-INIT FASM symdiff=60732 Δfmax(new−base)=40.16
PR16 init_s s29: vs a270789 BEL J=0.3941 PIP J=0.1011 non-INIT FASM symdiff=52515 Δfmax(new−base)=24.099999999999994
PR16 logic s7: vs a270789 BEL J=0.3549 PIP J=0.0822 non-INIT FASM symdiff=62358 Δfmax(new−base)=-7.1299999999999955
PR16 logic s13: vs a270789 BEL J=0.3525 PIP J=0.0840 non-INIT FASM symdiff=62268 Δfmax(new−base)=-8.930000000000007
PR16 logic s29: vs a270789 BEL J=0.3860 PIP J=0.0932 non-INIT FASM symdiff=60366 Δfmax(new−base)=-20.810000000000002
PR16 lutram s7: vs a270789 BEL J=0.2237 PIP J=0.0754 non-INIT FASM symdiff=69206 Δfmax(new−base)=-1.6799999999999784
PR16 lutram s13: vs a270789 BEL J=0.3018 PIP J=0.0963 non-INIT FASM symdiff=62339 Δfmax(new−base)=9.599999999999994
PR16 lutram s29: vs a270789 BEL J=0.3177 PIP J=0.0889 non-INIT FASM symdiff=63840 Δfmax(new−base)=-3.8300000000000125
T16 bram s7: vs a270789 BEL J=0.2974 PIP J=0.1087 non-INIT FASM symdiff=39665 Δfmax(new−base)=33.31999999999999
T16 bram s13: vs a270789 BEL J=0.3107 PIP J=0.1119 non-INIT FASM symdiff=39095 Δfmax(new−base)=7.090000000000003
T16 bram s29: vs a270789 BEL J=0.1473 PIP J=0.0807 non-INIT FASM symdiff=45950 Δfmax(new−base)=-21.95999999999998
T16 init_p s7: vs a270789 BEL J=0.2481 PIP J=0.0751 non-INIT FASM symdiff=68973 Δfmax(new−base)=-6.140000000000015
T16 init_p s13: vs a270789 BEL J=0.2748 PIP J=0.0855 non-INIT FASM symdiff=66653 Δfmax(new−base)=-2.8499999999999943
T16 init_p s29: vs a270789 BEL J=0.2827 PIP J=0.0823 non-INIT FASM symdiff=66357 Δfmax(new−base)=0.17000000000001592
T16 init_s s7: vs a270789 BEL J=0.3171 PIP J=0.0858 non-INIT FASM symdiff=56524 Δfmax(new−base)=13.329999999999984
T16 init_s s13: vs a270789 BEL J=0.2565 PIP J=0.0729 non-INIT FASM symdiff=60732 Δfmax(new−base)=40.16
T16 init_s s29: vs a270789 BEL J=0.3941 PIP J=0.1011 non-INIT FASM symdiff=52515 Δfmax(new−base)=24.099999999999994
T16 logic s7: vs a270789 BEL J=0.3695 PIP J=0.0865 non-INIT FASM symdiff=59178 Δfmax(new−base)=-0.08999999999997499
T16 logic s13: vs a270789 BEL J=0.3543 PIP J=0.0866 non-INIT FASM symdiff=59372 Δfmax(new−base)=5.719999999999999
T16 logic s29: vs a270789 BEL J=0.3195 PIP J=0.0885 non-INIT FASM symdiff=60523 Δfmax(new−base)=12.960000000000008
T16 lutram s7: vs a270789 BEL J=0.2237 PIP J=0.0754 non-INIT FASM symdiff=69206 Δfmax(new−base)=-1.6799999999999784
T16 lutram s13: vs a270789 BEL J=0.3018 PIP J=0.0963 non-INIT FASM symdiff=62339 Δfmax(new−base)=9.599999999999994
T16 lutram s29: vs a270789 BEL J=0.3177 PIP J=0.0889 non-INIT FASM symdiff=63840 Δfmax(new−base)=-3.8300000000000125

Machine-readable: `results/matched_v2/device_replication/runs/wp02_single_slot_5ac4cf6/placement_metrics.json`.
