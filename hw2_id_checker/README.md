# HW2: ID number checker

Reads ten digits over ten cycles and outputs whether the ID number is valid.

- Each digit is registered before use, so the arithmetic is not squeezed into the input delay; only the units digit of the running sum is kept.
- The first version used multipliers and modulo. Comparators and adders replaced them, then lookup tables written as `case` statements replaced the weights and the final check, which roughly halved the area to about 5,000.
- Digits 0 and 9 and positions 2, 5 and 9 are handled as special cases ahead of the tables.

Report: [report.pdf](report.pdf) (Chinese).
