# RTL designs in SystemVerilog

SystemVerilog designs I wrote in Fall 2024: five designs tuned for area and cycle time, a timed online test, a final project, and weekly labs including an FPGA accelerator. Each of the five designs was ranked by a score combining cycle time, latency and synthesized area.

| Folder | Design | What I did | Result |
| --- | --- | --- | --- |
| [hw1_calculation_task](hw1_calculation_task) | Combinational calculator, opcode plus six 4-bit inputs | 15-cell sorting network, then 8 opcode-selected operations | One-cycle combinational result |
| [hw2_id_checker](hw2_id_checker) | ID number checker | Replaced multipliers and modulo with lookup tables and special cases | Area roughly halved, to about 5,000 |
| [hw3_sales_fsm](hw3_sales_fsm) | Sale and restock controller | Four-state FSM with a handshake for restocking | Latency 0 when the item is in stock (report) |
| [hw4_motion_estimation](hw4_motion_estimation) | Block matching by sum of absolute differences | One-cycle datapath, two's-complement absolute value, 28-entry shift buffer, adders moved before the register to balance the stages | Cycle time 3.6, area 77,225.7 |
| [hw5_mips](hw5_mips) | MIPS subset | Pipeline with instruction fields trimmed at each stage | Cycle time 1.8, area 33,500.2 |
| [online_test_2024](online_test_2024) | Timed online test | Design written during the test | Area and latency of 8 versions in the log |
| [final_dcsformer](final_dcsformer) | Matrix product, row averages and weighted sums | FSM with pipelined multiply-accumulate, half of the symmetric matrix stored | Cycle time 4.2, 148 cycles, area 493,830.7 |
| [labs](labs) | Weekly labs, including FIR filtering on a Zynq FPGA | Lab designs | FPGA FIR 22.9x faster than the software version |

**Final project:** block diagram of the DCSformer FSM and datapath.

![DCSformer block diagram](figures/final_dcsformer_block_diagram.png)

**HW4, motion estimation:** datapath from input registers through the absolute differences to the minimum search.

![Motion estimation datapath](figures/hw4_motion_estimation_datapath.png)

Cycle time and area come from the `optimization_log.txt` in each folder, my synthesis notes per version; the HW2 numbers are from its report and the FPGA speedup from the lab report screenshot. The reports are the PDFs I submitted, in Chinese.

## What I wrote and what came from elsewhere

- Mine: every `.sv` design here, the reports, and the optimization logs. I wrote all of it by hand in Fall 2024, back when AI coding tools and agents were not yet much help with RTL design.
- Provided: the specs, testbenches, patterns and synthesis scripts, the module templates, and the register module inside `CT.sv`. Only that register module is included. Lab 9 used the VLSI Signal Processing Lab's FPGA materials.
- Without those testbenches these designs do not simulate on their own.
