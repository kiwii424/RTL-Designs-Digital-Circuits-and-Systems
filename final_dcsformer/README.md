# Final project: DCSformer

An FSM with six states (`S_idle`, `S_in`, `S_sum`, `S_avg`, `S_w`, `S_wait`). Inputs fill an 8x16 matrix; a pipelined multiply builds its 8x8 product, storing only half because the product is symmetric. Row sums, an average and eight pipelined weighted products then produce each output row.

The block diagram is on the [repo front page](../README.md).

Best version: 148 cycles, cycle time 4.3, area 483,369.2 ([optimization_log.txt](optimization_log.txt), version 23). Report: [report.pdf](report.pdf) (Chinese).
