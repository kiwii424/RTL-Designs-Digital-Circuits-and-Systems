# HW5: MIPS subset

Pipelined MIPS subset. The first version had three register stages (input, compute, output). Splitting the compute stage further moved the critical path and brought the cycle time to about 2.1, with area near 40,000; later trimming reached the numbers below. Each stage drops the instruction fields later stages do not need, for example only 3 bits of Rs and Rt.

**Stage 1:** decoding and trimming the instruction.

![HW5 first stage](pipeline.png)

Best version: cycle time 1.8, area 33,500.2 ([optimization_log.txt](optimization_log.txt), version 04). Report: [report.pdf](report.pdf) (Chinese).
