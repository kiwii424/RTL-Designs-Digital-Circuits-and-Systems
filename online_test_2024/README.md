# 2024 online test

Written during a timed online test. The design reads the constraints of a small two-variable integer program (coefficients `a1`, `a2` and bound `b` per constraint), finds the bounds of the feasible region, searches the integer points inside it, and outputs the largest objective value. The score is latency × area.

**Search:** an FSM finds the bounds, then checks several grid points per cycle.

![Online test search](../figures/online_test_search.svg)

## What I tried

The first version checked one point per cycle. Each later version copied the check logic to cover more points at once: 2, 3 and then 4 x values per cycle, then 4 x by 2 y, then 4 x by 3 y. Latency fell from 15,526 to 2,261 while the area grew from about 34,000 to 133,000. Version 07 had the lowest product; version 08 added the edge handling from version 04 on top and came out slightly worse.

**Latency against area for the 8 versions:** version 07 has the lowest latency × area.

![Online test latency and area](../figures/online_test_latency_area.svg)

Numbers from [optimization_log.txt](optimization_log.txt).

## Files

- [LP.sv](LP.sv): the version I submitted.
