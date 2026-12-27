# HW1: calculation task

A combinational block that reads six 4-bit inputs and a 5-bit opcode and returns a 9-bit result in the same cycle. Every input first goes through a provided register-file lookup that maps it to a 5-bit value.

**Architecture:** the six values go through a sorting network, then the top two opcode bits pick the order and the low three bits pick the operation.

![HW1 sorting network and opcode path](../figures/hw1_sorting_network.svg)

## What I built

- **Sorting network.** Six values sorted with 15 two-input compare-and-swap cells in 6 levels (odd-even transposition), written as a reusable `comp` module wired level by level. No loops or sequential logic, so it synthesizes to a fixed comparator tree.
- **Order select, `opcode[4:3]`.** Sorted ascending, sorted descending, inputs reversed, or inputs as given.
- **Operation, `opcode[2:0]`.**

| `opcode[2:0]` | Output |
| --- | --- |
| 000 | How many of the six values are at least their average |
| 001 | `n0 + n5` |
| 010 | `(n3 * n4) / 2` |
| 011 | `n0 + 2 * n2` |
| 100 | `n1 & n2` |
| 101 | `~n0` |
| 110 | `n3 ^ n4` |
| 111 | `n1 << 1` |

`n0` to `n5` are the six values after the order select.

## Files

- [CT.sv](CT.sv): the whole design. The `register_file` module at the end was provided and is unchanged; the rest is mine.
- [report.pdf](report.pdf): my write-up in Chinese.
