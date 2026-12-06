# Draft issue for YosysHQ/nextpnr

Not filed. Checked against `master` on 6 Dec 2026 and against the open issues that mention the same log line. This is the text to paste if it is filed later.

## Title

HeAP's default per-cell budget is up to 1e9 attempts, and a stuck cell prints nothing

## Body

`nextpnr-xilinx` as shipped by openXC7, which reports itself as nextpnr 1.0.0, placed a 74.9% Artix-7 200T netlist with the default HeAP placer. The last log line was:

```
Running main analytical placer, max placement attempts per cell = 2147483646
```

Nothing else was printed. The process stayed at 100% CPU, with its RSS swapped out, for 41 hours, and was killed. YosysHQ/nextpnr has no tag named 1.0.0 (the tags on 6 Dec 2026 run from `nextpnr-0.1` through `nextpnr-0.11.1`), so this draft does not claim that number is still computed that way upstream.

On `master` the same day, `common/place/placer_heap.cc` sets the default when `placerHeap/cellPlacementTimeout` is positive (default divisor 8):

```c++
cell_placement_timeout = std::min<uint64_t>(
    1000000000, std::max<uint64_t>(10000, (uint64_t(ctx->cells.size()) * uint64_t(ctx->cells.size()) /
                                            timeout_divisor)));
```

The comment above it says the number is large and exists so the process does not run forever. For a design of about 10^5 cells, `n*n/8` is above 1e9, so the cap is 1e9 attempts for one cell. `legalise_cell` does not log while it is inside that loop. A cell that never finds a site looks identical to a placer that is making progress.

This is not issue #1371, where the cap of 10001 fires and the placer errors. It is not issue #1621, which is the ripup-radius `min` change. The signed clamp that printed 2147483646 is not in the `master` function above. What is still there is a default of up to 1e9 silent attempts.

A bound nearer the 10000 floor, or a log line every so often inside `legalise_cell`, would make the hang visible. `--placer-heap-cell-placement-timeout` already exists; the default is the part that bites.

## What we did instead

This repository's xc7 wrapper defaults to `--placer static` and, if HeAP is selected, passes a finite `--placer-heap-cell-placement-timeout`. That workaround is not a patch to nextpnr.
