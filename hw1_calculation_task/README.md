# HW1: calculation task

A combinational block that reads six 4-bit inputs and a 5-bit opcode and returns a 9-bit result in the same cycle. Every input first goes through a provided register-file lookup that maps it to a 5-bit value.

**Architecture:** the six values go through a sorting network, then the top two opcode bits pick the order and the low three bits pick the operation.

![HW1 sorting network and opcode path](../figures/hw1_sorting_network.svg)

## What I built

Everything is combinational, so the result is ready in the same cycle the inputs arrive.

The sort is built from one small `comp` cell: a single comparator that drives two multiplexers, the smaller value on one output and the larger on the other. I wired 15 of these cells level by level into an odd-even transposition network, alternating between pairs (0,1), (2,3), (4,5) and pairs (1,2), (3,4). For n values, n such levels are enough to sort any input order, so six levels cover the six values, and the network has no loops or registers to synthesize. I checked the wiring in Python against every ordering of six distinct values.

After the sort, `opcode[4:3]` picks the order of the six values:

| `opcode[4:3]` | `n0` to `n5` |
| --- | --- |
| 11 | sorted, smallest first |
| 10 | sorted, largest first |
| 01 | inputs in reverse order |
| 00 | inputs as given |

Then `opcode[2:0]` picks the operation:

| `opcode[2:0]` | Output |
| --- | --- |
| 000 | How many of the six values are at least their average (rounded down) |
| 001 | `n0 + n5` |
| 010 | `(n3 * n4) / 2` |
| 011 | `n0 + 2 * n2` |
| 100 | `n1 & n2` |
| 101 | `~n0` |
| 110 | `n3 ^ n4` |
| 111 | `n1 << 1` |

## Files

- [CT.sv](CT.sv): the whole design. The `register_file` module at the end was provided and is unchanged; the rest is mine.
