# HW3: sale and restock controller

A shop controller for four products (nuggets, fried rice, apples, peaches). Each order asks for up to 7 of each item. If everything is in stock, the controller computes the price, splits it into tens, fives and ones, and updates the stock. If anything is short, it restocks from a refrigerator and a kitchen over a valid/ready handshake before going back to idle.

**FSM:** four states; the restock path talks to two suppliers.

![HW3 FSM](../figures/hw3_fsm.svg)

## How the design came together

I split the controller into four states. `S_idle` registers the order on `in_valid`, so the logic does not share the cycle with the input delay, and compares it against all four stock counters at once.

To save area, my first version computed the price and sold in the same cycle. That failed timing, so I split it the way a pipeline would: `S_cal` computes the price, and `S_sell` splits it into tens, fives and ones and updates the stock one cycle later. With stock available, the output is still ready with no extra latency.

For the split into tens, fives and ones I first tried the lookup approach from HW2, but it does not scale to numbers this large. Simplifying the logic with a Karnaugh map did not save much area either, because the values have too many bits.

When an item is short, `S_lack` restocks the four items in turn. For each one the controller raises `valid_refri` or `valid_kitch`, drives `product_out` and `number_out`, and waits for the matching `ready` before updating the counter.

After the design passed, I tried several larger restructurings. They introduced bugs and did not beat the earlier versions, so I went back to the earlier architecture; the remaining tuning brought the area down by about 300.

**Original hand-drawn FSM** from my report:

![HW3 FSM from the report](fsm.png)

## Files

- [DCSTCO.sv](DCSTCO.sv): the final version.
- [report.pdf](report.pdf): my write-up in Chinese.
