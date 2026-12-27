# HW2: ID number checker

Checks whether a 10-character national ID number is valid. The first character (a letter, encoded as 10 to 35) and the nine digits arrive one per cycle on a 6-bit input; the result comes out right after the last digit. Each character is multiplied by a position weight, the products are summed, and the last digit must equal `(10 - sum) mod 10`. The score was synthesized area under a fixed clock.

**Datapath:** every arithmetic step is replaced by a lookup, and only the units digit of the sum is ever stored.

![HW2 datapath](../figures/hw2_datapath.svg)

## How I cut the area

My first version did the arithmetic the way the spec describes it, with a multiplier for each position weight and `%` for the check. It passed, but the area was over 10,000, and most of that came from the multipliers and the modulo.

I replaced them with comparators and adders, and the area went down, though not far enough. While writing the signals I realized every weighted value could be looked up instead of computed, so I rewrote the weights and the final check as small `case` tables. That also removed one variable, and the area dropped by almost half, to about 5,000.

After that I pulled out the regular cases. A 0 contributes 0 at any position and a 9 contributes the position count, so both are handled before the table, and positions 2, 5 and 9 use a comparison instead of a full 0 to 9 table. Moving the combinational expressions outside the flip-flops saved a little more area and made negative slack less likely. One result I did not expect: making the digit register one bit wider than it needed to be also lowered the area.

Timing took a few tries. I first wanted to compute while each digit arrived, but the input external delay left too little of the cycle for the arithmetic. Switching that logic to the negative clock edge to get half a cycle also failed timing. What worked was registering each digit first and computing in the next cycle. Only the units digit of the running sum is stored (4 bits), since the check only needs `sum mod 10`.

## Files

- [IDC.sv](IDC.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese, including the area at each step.
