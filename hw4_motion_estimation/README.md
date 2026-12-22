# HW4: motion estimation

Find the best match of a block inside a search area by the sum of absolute differences, scored on cycle time times cycles times area.

- One cycle: the last input goes straight into the arithmetic, with registers placed mid-datapath instead of at input and output.
- Absolute difference through two's complement: subtract once and check the sign bit instead of comparing first.
- Partial sums moved before the register to balance the two stages.
- A 28-entry shift buffer instead of the full search area took the area from about 150,000 to about 80,000.

Best version: cycle time 3.6, area 77,225.7 ([optimization_log.txt](optimization_log.txt), version 11). Report: [report.pdf](report.pdf) (Chinese).
