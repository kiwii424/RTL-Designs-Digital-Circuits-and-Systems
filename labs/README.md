# Labs

| Lab | Topic | File |
| --- | --- | --- |
| 1 | Bitwise operations and comparison | [lab01_Comb.sv](lab01_Comb.sv) |
| 2 | Merge sort | [lab02_Sort.sv](lab02_Sort.sv) |
| 3 | Serial-in parallel-out | [lab03_SIPO.sv](lab03_SIPO.sv) |
| 4 | Matrix subtraction | [lab04_IMG_SUB.sv](lab04_IMG_SUB.sv) |
| 5 | Handshake interface | [lab05_inter.sv](lab05_inter.sv) |
| 6 | Testbench pattern generator | [lab06_pattern.sv](lab06_pattern.sv) |
| 7 | Pipelined multiplier | [lab07_P_MUL.sv](lab07_P_MUL.sv) |
| 8 | Pipeline | [lab08_PIPE.sv](lab08_PIPE.sv) |
| 9 | Low-pass FIR filter on a Zynq FPGA | [lab09_fpga_fir](lab09_fpga_fir) |
| 10 | Clock domain crossing with a handshake synchronizer | [lab10_CDC.sv](lab10_CDC.sv), [lab10_Handshake_syn.v](lab10_Handshake_syn.v) |

**Lab 9:** the hardware FIR filter output on the board; the notebook reports a 22.9x speedup over the software filter.

![Lab 9 FIR result](lab09_fpga_fir/fir_hw_result.png)

Lab 9 holds the Vivado block design script (`fir_accel.tcl`, for the xc7z020) and its wrapper.
