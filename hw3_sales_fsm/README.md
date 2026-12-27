# HW3: sale and restock controller

A shop controller for four products (nuggets, fried rice, apples, peaches). Each order asks for up to 7 of each item. If everything is in stock, the controller computes the price, splits it into tens, fives and ones, and updates the stock. If anything is short, it restocks from a refrigerator and a kitchen over a valid/ready handshake before going back to idle.

**FSM:** four states; the restock path talks to two suppliers.

![HW3 FSM](../figures/hw3_fsm.svg)

## What I built

- **Stock check in `S_idle`.** The order is registered on `in_valid` (so the logic does not share the cycle with the input delay) and compared against all four stock counters at once.
- **Price and selling in separate states.** I first computed the price and sold in the same cycle to save area; that failed timing, so `S_cal` computes the price and `S_sell` splits the price and updates the stock one cycle later. With stock available, the output is ready with no extra latency.
- **Restock handshake in `S_lack`.** The four items are restocked in turn. For each one the controller raises `valid_refri` or `valid_kitch`, drives `product_out` and `number_out`, and waits for the matching `ready` before updating the counter.
- After the design passed, the remaining tuning brought the area down by about 300.

**Original hand-drawn FSM** from my report:

![HW3 FSM from the report](fsm.png)

## Files

- [DCSTCO.sv](DCSTCO.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese.
