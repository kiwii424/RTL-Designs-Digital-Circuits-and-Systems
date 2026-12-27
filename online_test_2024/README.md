# 2024 online test

Written during a timed online test. The design reads the constraints of a small two-variable integer program (coefficients `a1`, `a2` and bound `b` per constraint), finds the bounds of the feasible region, searches the integer points inside it, and outputs the largest objective value. The score is latency × area.

**Search:** an FSM finds the bounds, then checks several grid points per cycle.

![Online test search](../figures/online_test_search.svg)

## What I tried

My first version checked one point per cycle: latency 15,526 at an area of about 34,000. Latency dominated the product, so each later version copied the check logic to test more points at once. Checking 2 x values per cycle cut the latency to 8,677, 3 to 6,273 and 4 to 5,087, while the area grew to about 68,000.

Then I copied in the y direction as well. 4 x by 2 y brought the latency to 2,971, and 4 x by 3 y to 2,261 at an area of about 133,000, which gave the lowest latency × area (version 07).

Version 04 had added edge handling; it lowered the latency a little but cost more area than it saved. Version 08 put that edge handling on top of version 07 and came out slightly worse for the same reason.

**Latency against area for the 8 versions:** version 07 has the lowest latency × area.

![Online test latency and area](../figures/online_test_latency_area.svg)

Numbers from [optimization_log.txt](optimization_log.txt).

## Files

- [LP.sv](LP.sv): the version I submitted.
