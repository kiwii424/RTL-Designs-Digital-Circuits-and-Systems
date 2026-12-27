# Labs

Ten short SystemVerilog labs, from combinational logic to pipelines, handshakes, clock-domain crossing and an FPGA accelerator.

| Lab | Topic | Outcome |
| --- | --- | --- |
| [Lab 1](#lab-1) | Combinational logic | Bitwise operations, two sums, smaller and larger output |
| [Lab 2](#lab-2) | Comparator network | Median of five inputs in one cycle |
| [Lab 3](#lab-3) | Serial in, parallel out | 4-bit shift register |
| [Lab 4](#lab-4) | Image subtraction | Nine pixel differences between two 3 × 3 images |
| [Lab 5](#lab-5) | Bus interconnect | Two inputs routed to two slaves over valid / ready |
| [Lab 6](#lab-6) | Testbench | Random stimulus and a golden model for four modes |
| [Lab 7](#lab-7) | Pipelined multiplier | 48 × 48-bit product from nine 16 × 16 partial products |
| [Lab 8](#lab-8) | Pipeline | Mode-selected multiply or add across register stages |
| [Lab 9](#lab-9) | FIR filter on a Zynq FPGA | 22.9x faster than the software filter |
| [Lab 10](#lab-10) | Clock domain crossing | Data passed between two clocks through a handshake synchronizer |

<a id="lab-1"></a>

## Lab 1

- Problem: combine four 4-bit inputs with XNOR, OR, AND and XOR, add the results in two pairs, and output the two sums in order.
- Built: purely combinational `assign` logic with a single compare that drives both outputs.

**Lab 1:** the four bitwise results are added in pairs, and one comparator orders the two sums.

![Lab 1 diagram](../figures/labs/lab01.svg)

- Code: [lab01_Comb.sv](lab01_Comb.sv)

<a id="lab-2"></a>

## Lab 2

- Problem: output the median of five 6-bit numbers.
- Built: ten compare-and-swap steps written as `assign` statements; only the path to the middle value is used.

**Lab 2:** the ten compare-and-swap steps on the five inputs; the middle wire ends as the median.

![Lab 2 diagram](../figures/labs/lab02.svg)

- Code: [lab02_Sort.sv](lab02_Sort.sv)

<a id="lab-3"></a>

## Lab 3

- Problem: turn a serial bit stream into a 4-bit parallel output.
- Built: a 4-bit shift register that takes one bit per valid cycle and always shows the last four bits.

**Lab 3:** each valid cycle shifts the register by one bit.

![Lab 3 diagram](../figures/labs/lab03.svg)

- Code: [lab03_SIPO.sv](lab03_SIPO.sv)

<a id="lab-4"></a>

## Lab 4

- Problem: read two 3 × 3 images pixel by pixel (18 values of 4 bits) and output the nine differences.
- Built: an input buffer filled by a counter, combinational subtraction, and an output counter that streams the nine results.

**Lab 4:** 18 pixels are buffered, then nine subtractors give the differences.

![Lab 4 diagram](../figures/labs/lab04.svg)

- Code: [lab04_IMG_SUB.sv](lab04_IMG_SUB.sv)

<a id="lab-5"></a>

## Lab 5

- Problem: route data from two inputs to two slave devices, each with its own valid / ready handshake.
- Built: an FSM that serves input 2 first when both arrive. Bit 6 of the data picks the slave and bits 5 to 3 are the address; the FSM raises the matching `valid`, waits for `ready`, and reports the handshake.

**Lab 5:** the interconnect FSM. Input 2 is served first, and the tmp state sends input 1 next.

![Lab 5 diagram](../figures/labs/lab05.svg)

- Code: [lab05_inter.sv](lab05_inter.sv)

<a id="lab-6"></a>

## Lab 6

- Problem: write the testbench instead of the design.
- Built: a pattern module that generates random inputs and a random mode, computes the expected result for each of the four modes, and checks every output against it.

**Lab 6:** my testbench drives random inputs, computes the expected answer and checks five rules on every output.

![Lab 6 diagram](../figures/labs/lab06.svg)

- Code: [lab06_pattern.sv](lab06_pattern.sv)

<a id="lab-7"></a>

## Lab 7

- Problem: multiply 48-bit numbers fast enough to meet a short clock.
- Built: each operand split into three 16-bit parts, nine 16 × 16 partial products computed and registered, then shifted and summed into the 96-bit result over the next stages.

**Lab 7:** the larger of each input pair is split into three 16-bit parts, giving nine partial products.

![Lab 7 diagram](../figures/labs/lab07.svg)

- Code: [lab07_P_MUL.sv](lab07_P_MUL.sv)

<a id="lab-8"></a>

## Lab 8

- Problem: compute one of three operations chosen by `mode` (a product, a sum, or a product of products) at a high clock rate.
- Built: input, multiply and output register stages, with the mode carried along the pipeline next to the data.

**Lab 8:** three register stages, with the mode carried next to the data.

![Lab 8 diagram](../figures/labs/lab08.svg)

- Code: [lab08_PIPE.sv](lab08_PIPE.sv)

<a id="lab-9"></a>

## Lab 9

- Problem: run a low-pass FIR filter in programmable logic on a Zynq board and compare it with the same filter in software.
- Built: a Vivado block design (`fir_accel.tcl`, for the xc7z020) and its wrapper, driven from a Python notebook on the board.
- Outcome: the hardware filter ran 22.9x faster than the SciPy filter.

**Lab 9:** the FIR filter runs in programmable logic, driven from Python on the ARM core.

![Lab 9 diagram](../figures/labs/lab09.svg)

**Lab 9 result:** the hardware filter output on the board.

![Lab 9 FIR result](lab09_fpga_fir/fir_hw_result.png)

- Code: [lab09_fpga_fir](lab09_fpga_fir)

<a id="lab-10"></a>

## Lab 10

- Problem: send 8-bit data from one clock domain to another without losing or duplicating values.
- Built: two FSMs, one per clock, connected through a handshake synchronizer; the receiving side outputs the sum of the two 4-bit halves.

**Lab 10:** the two FSMs and the handshake synchronizer between the clock domains.

![Lab 10 diagram](../figures/labs/lab10.svg)

- Code: [lab10_CDC.sv](lab10_CDC.sv), [lab10_Handshake_syn.v](lab10_Handshake_syn.v)
