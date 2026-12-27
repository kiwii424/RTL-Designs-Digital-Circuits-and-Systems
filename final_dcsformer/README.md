# Final project: DCSformer

A hardware block for an attention-style computation. It takes an 8 × 16 input matrix I, computes the 8 × 8 product I·Iᵀ, takes the average of each row, applies a threshold against that average, and produces each output row as a weighted sum. The score is cycles × cycle time × area.

**Block diagram** from my report: the six FSM states and the datapath inside each.

![DCSformer block diagram](../figures/final_dcsformer_block_diagram.png)

## How it works

1. `S_in`: the inputs fill `matrix[8][16]`. I pipelined the multiply to keep the cycle time down; it accumulates into `mm[8][8]`, and because the pipeline delays each result by two cycles, the state only advances two counts later. Since I·Iᵀ is symmetric, only one side of the diagonal is stored, which halves that storage.
2. `S_sum`: each row of `mm` is summed, reading the missing half from its mirror entry.
3. `S_avg`: the row sum is divided by 8.
4. `S_w`: each entry is checked against the row average (and which side of the diagonal it is on), then eight pipelined products are summed into one output row.
5. `S_wait`: after the eighth row the outputs go out. The output register adds one cycle, so this state waits for it before the FSM resets and returns to `S_idle`.

## How the score came down

My first version (01) ran at cycle time 9.5 and took 345 cycles, with an area of about 284,000. In version 02 I advanced the multiply counter by 2 per step. That cut the cycles to 217, and I tightened the clock to 6.5; 6.0 failed timing.

Next I tried four multipliers in parallel and stepped the weight counter by 2 (03, 185 cycles), stepped the sum counter by 2 instead (04, 201 cycles), and then did both (05, 169 cycles). Each extra multiplier adds area, but the cycles fell by more, so the score kept dropping. Going back to two multipliers with both counters stepping by 2 (06) saved area but took 265 cycles, and the score was clearly worse.

Removing the output state `S_out` (07) brought the cycles to 162. Adding a buffer `b[]` (08) brought them to 150 for a score of about 456 million. Taking the buffer out again with three multipliers (09) needed 210 cycles, which was worse.

In the last versions (21 to 23) the design ran in 140 to 148 cycles, and I tightened the clock step by step from 6.0. Below 4.2 the area grew faster than the cycle time shrank: at 4.1 the area rose to about 511,000 and the score went up, and 4.0 failed timing. The lowest score came at 4.2, the version I submitted.

The hardest bug came from control. Every state is driven by counters, and I first tried to share one counter between states. That created a loop I did not notice, and the first test pattern hung until I found and fixed it.

**Score by version:** cycles × cycle time × area, best run of each version.

![DCSformer score by version](../figures/dcsformer_score_by_version.svg)

| Version | Cycles | Cycle time | Area | Score |
| --- | --- | --- | --- | --- |
| 01 | 345 | 9.5 | 283,552.3 | 929,342,730 |
| 08 | 150 | 6.5 | 467,399.1 | 455,714,143 |
| 23 | 148 | 4.2 | 493,830.7 | 306,965,162 |

Numbers from [optimization_log.txt](optimization_log.txt); the chart script is [make_dcsformer_score.py](../figures/make_dcsformer_score.py).

## Files

- [DCSformer.sv](DCSformer.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese.
