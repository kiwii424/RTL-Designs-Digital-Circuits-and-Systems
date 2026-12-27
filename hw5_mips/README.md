# HW5: MIPS subset

A pipelined processor for a subset of MIPS: `addi` and the R-type `add`, `and`, `or`, `nor`, `sll` and `srl`, over six registers whose values are the outputs. It also flags invalid instructions. The score is cycle time × cycles × area; one test run takes about 5,000 cycles.

**Pipeline:** three stages, and each one drops the instruction fields the later stages do not use.

![HW5 pipeline](../figures/hw5_pipeline.svg)

## How the design changed

1. **Three register stages first:** input, compute, output. This keeps the input delay out of the arithmetic, but the compute stage did almost everything and held the critical path.
2. **Decode in stage 1.** Smaller, but stage 1 plus the input delay kept the cycle time near 2.5 and the score got worse, so I dropped it.
3. **Split the compute stage.** One more register stage raised the latency slightly and the area to about 39,000, but the cycle time fell to about 2.0.
4. **Trim fields at every stage.** Rs and Rt only need 3 bits, the opcode needs 1 bit once the error check is done, and the immediate keeps all 15 bits only for I-type instructions; R-type keeps just Rd, the 4-bit function and the shift amount. At cycle time 2.0 the area fell from 38,992 to 30,979.

**Cycle-time sweep of the final version:** a shorter cycle needs more area, but the score still improved down to 1.8; 1.7 failed timing.

![HW5 cycle-time sweep](../figures/hw5_cycle_time_sweep.svg)

**Stage 1 as drawn in my report:** decoding and trimming the instruction.

![HW5 first stage](pipeline.png)

Best version: cycle time 1.8, 5,004 cycles, area 33,500.2, score 301,742,776 ([optimization_log.txt](optimization_log.txt), version 04).

## Files

- [MIPS.sv](MIPS.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese.
