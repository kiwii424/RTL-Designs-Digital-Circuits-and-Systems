# HW2: ID number checker

Checks whether a 10-character national ID number is valid. The first character (a letter, encoded as 10 to 35) and the nine digits arrive one per cycle on a 6-bit input; the result comes out right after the last digit. Each character is multiplied by a position weight, the products are summed, and the last digit must equal `(10 - sum) mod 10`. The score was synthesized area under a fixed clock.

**Datapath:** every arithmetic step is replaced by a lookup, and only the units digit of the sum is ever stored.

![HW2 datapath](../figures/hw2_datapath.svg)

## How I cut the area

1. **First pass, direct arithmetic.** Multipliers for the weights and `%` for the check. Area was over 10,000.
2. **Comparators and adders** instead of the multipliers and modulo. Area dropped.
3. **Lookup tables.** The weighted value of each character at each position is a small `case` table, and so is the final check. One variable went away and the area roughly halved, to about 5,000.
4. **Special cases ahead of the tables.** A 0 always contributes 0 and a 9 contributes the position count, so those skip the table; positions 2, 5 and 9 use a comparison instead of a full 0 to 9 table.
5. **Register first, compute next cycle.** Each digit is registered before use, so the arithmetic does not share the cycle with the input delay, and the combinational expressions sit outside the flip-flops. This also kept slack positive.

Only the units digit of the running sum is kept (4 bits), since the check only needs `sum mod 10`.

## Files

- [IDC.sv](IDC.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese, including the area at each step.
