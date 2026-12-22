# HW3: sale and restock controller

Four states: check stock (`S_idle`), compute the price (`S_cal`), sell (`S_sell`), and restock through a handshake (`S_lack`). Price calculation and selling first shared one cycle, which failed timing, so they were split into two states.

**FSM:** states and transitions.

![HW3 FSM](fsm.png)

Report: [report.pdf](report.pdf) (Chinese).
