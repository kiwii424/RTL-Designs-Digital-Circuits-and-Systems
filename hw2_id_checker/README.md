# HW2: ID number checker

Checks whether a 10-character national ID number is valid. The first character (a letter, encoded as 10 to 35) and the nine digits arrive one per cycle on a 6-bit input; the result comes out right after the last digit. Each character is multiplied by a position weight, the products are summed, and the last digit must equal `(10 - sum) mod 10`. The score was synthesized area under a fixed clock.

**Datapath:** every arithmetic step is replaced by a lookup, and only the units digit of the sum is ever stored.

![HW2 datapath](../figures/hw2_datapath.svg)

## How I cut the area

My first version did the arithmetic the way the spec describes it, with a multiplier for each position weight and `%` for the check. The area was over 10,000. Multipliers and a modulo are large, slow blocks, and here they only ever see a few small values, so they looked like the place to start.

I replaced them with comparators and adders, and the area went down, though not far enough. While writing the signals I realized that each character has only ten possible values at each position, so every weighted value could be looked up instead of computed. I rewrote the weights and the final check as small `case` tables. That also removed one variable, and the area dropped by almost half, to about 5,000.

Then I looked for patterns the table did not need to cover. A 0 contributes 0 at any position and a 9 contributes the position count, so both are handled before the table, and positions 2, 5 and 9 use a comparison instead of a full 0 to 9 table. Each special case removes table entries, so each one took a little more area off. Moving the combinational expressions outside the flip-flops and registering only the values I needed saved a little more and made negative slack less likely.

One result I did not expect: making the digit register one bit wider than it needed to be lowered the area. An unused bit should cost nothing, so the difference came from how synthesis mapped the logic, not from the design itself.

## Timing

I first wanted to compute while each digit arrived. The input external delay takes part of the cycle, so the arithmetic did not have enough time left. I then tried the negative clock edge, hoping to get half a cycle for the computation, but half a cycle was even less time and slack went negative. What worked was registering each digit first and computing in the next cycle, so the arithmetic gets a full cycle of its own. Only the units digit of the running sum is stored (4 bits), since the check only needs `sum mod 10`.

Before that, while I still computed right after storing the value, the long expression caused trouble in simulation too. With blocking assignments in the combinational block, the first test pattern failed; switching to non-blocking passed the first two patterns but still failed the third. That taught me not to look for a lucky version and to follow how the hardware actually works.

## Files

- [IDC.sv](IDC.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese, including the area at each step.
