# HW4: motion estimation

Find where a small block best matches inside a larger search area, using the sum of absolute differences (SAD), and output the motion vector. The score is cycle time × cycles × synthesized area, so both speed and size count.

**Datapath:** input registers, absolute differences, partial sums, then the minimum search.

![Motion estimation datapath](../figures/hw4_motion_estimation_datapath.png)

## How the design changed

My first version (01) took 20 cycles at a cycle time of 7.9, with an area of about 152,000. Making the output logic combinational (02) halved the cycle count to 10. I then tried the comparison as its own module (03) and written inline (04); both stayed around 160,000 in area.

The cycle time was still near 8, so I started pipelining. More stages (05) shortened the cycle to 5.5 but doubled the cycles back to 20. Since the score multiplies cycle time by cycles, 5.5 × 20 = 110 is worse than 7.9 × 10 = 79, and the score went up. So I kept 10 cycles and moved the register instead: right after the comparison (06), then after the comparison and the count, before the sum (07). The cycle time came down to 4.5.

The biggest gain was reaching one cycle (08), because the cycle count multiplies everything else. Registers at the input and output would leave one long path through all the arithmetic, so I put the registers in the middle of the datapath and sent the last input byte straight into the arithmetic. A register in the middle also keeps the input external delay away from the long additions. The search buffer got smaller too: after the first SAD, the oldest stored value is never needed again, so a 28-entry shift buffer replaces the full search area. The area fell from about 150,000 to about 80,000.

Next was the absolute difference. My early versions chose "bigger minus smaller" with if/else and extra subtractors, then with a compare module, which still took two steps: compare, then subtract. Two's complement made it one (09): subtract once, check the sign bit, and negate if it is negative.

The critical path then sat in the large additions after the register. A pipeline gains the most when its stages take about the same time, so I moved partial sums in front of the register (10), and only the last input still waits for the register before its add. The partial sums need wider registers and more area, but both changes together (11) gave the best score, at cycle time 3.6. I could push the cycle time to 3.4, but synthesis needed more area to meet the shorter clock, and the score came out slightly worse.

The last changes were small: datapath logic moved from `always_comb` with counters to plain `assign`s, since the register already separates the stages, signals were shared, and resets came off the registers that never need an initial value, which alone saved about 10,000 in area.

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
