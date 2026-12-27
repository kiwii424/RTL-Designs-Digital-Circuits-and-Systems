# HW4: motion estimation

Find where a small block best matches inside a larger search area, using the sum of absolute differences (SAD), and output the motion vector. The score is cycle time × cycles × synthesized area, so both speed and size count.

**Datapath:** input registers, absolute differences, partial sums, then the minimum search.

![Motion estimation datapath](../figures/hw4_motion_estimation_datapath.png)

## How the design changed

1. **Pick the architecture before coding.** Since the score multiplies by the cycle count, the goal was a single cycle. Registers at the input and output would leave one long path, so the registers sit in the middle of the datapath and the last input byte goes straight into the arithmetic.
2. **Absolute difference without a comparator.** The first version chose "bigger minus smaller" with if/else and extra subtractors. A compare module helped, and then two's complement removed the extra step: subtract once, check the sign bit, and negate if needed. Area and cycle time both went down.
3. **Balance the two stages.** The critical path was in the large additions after the register, so I moved partial sums in front of it. Only the last input still has to pass the register before its add. Cycle time reached 3.4.
4. **Smaller search buffer.** After the first SAD is computed, the first stored value is never needed again, so a 28-entry shift buffer replaces the full search area. Area fell from about 150,000 to about 80,000.
5. **Small clean-ups.** Datapath logic moved from `always_comb` with counters to plain `assign`s, resets were removed from registers that do not need them, and signals were shared. Each saved a little more area.

**Score by version:** cycle time × cycles × area, best run of each version (log scale). Version 08 is the switch to one cycle.

![HW4 score by version](../figures/hw4_score_by_version.svg)

| Version | Change | Cycle time | Cycles | Area | Score |
| --- | --- | --- | --- | --- | --- |
| 01 | First working design | 7.9 | 20 | 152,512.1 | 24,096,914 |
| 07 | Register moved after the compare and count | 4.5 | 10 | 154,381.6 | 6,947,170 |
| 08 | One cycle, smaller search buffer | 4.2 | 1 | 83,083.5 | 348,951 |
| 11 | Two's complement, partial sums before the register | 3.6 | 1 | 77,225.7 | 278,013 |

Numbers from [optimization_log.txt](optimization_log.txt), my synthesis notes for each version; the chart script is [make_log_charts.py](../figures/make_log_charts.py).

## Files

- [ME.sv](ME.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese.
