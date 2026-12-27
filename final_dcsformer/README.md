# Final project: DCSformer

A hardware block for an attention-style computation. It takes an 8 × 16 input matrix I, computes the 8 × 8 product I·Iᵀ, takes the average of each row, applies a threshold against that average, and produces each output row as a weighted sum. The score is cycles × cycle time × area.

**Block diagram** from my report: the six FSM states and the datapath inside each.

![DCSformer block diagram](../figures/final_dcsformer_block_diagram.png)

## How it works

1. **`S_in`:** the inputs fill `matrix[8][16]`. The multiply is pipelined and accumulates into `mm[8][8]`. Since I·Iᵀ is symmetric, only one side of the diagonal is stored.
2. **`S_sum`:** each row of `mm` is summed, reading the missing half from its mirror entry.
3. **`S_avg`:** the row sum is divided by 8.
4. **`S_w`:** the averaged row and the weights are split into eight pipelined products and summed into one output row.
5. **`S_wait`:** after the eighth row, the outputs are sent out and the FSM returns to `S_idle`.

## How the score came down

I kept a log of every version. Early versions changed how many multipliers ran in parallel (two, three or four) and when the sum and weight counters advanced; later ones removed an output state, added and removed buffers, and tightened the clock.

**Score by version:** cycles × cycle time × area, best run of each version.

![DCSformer score by version](../figures/dcsformer_score_by_version.svg)

| Version | Cycles | Cycle time | Area | Score |
| --- | --- | --- | --- | --- |
| 01 | 345 | 9.5 | 283,552.3 | 929,342,730 |
| 08 | 150 | 6.5 | 467,399.1 | 455,714,143 |
| 23 | 148 | 4.3 | 483,369.2 | 307,616,139 |

Numbers from [optimization_log.txt](optimization_log.txt); the chart script is [make_dcsformer_score.py](../figures/make_dcsformer_score.py).

## Files

- [DCSformer.sv](DCSformer.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese.
