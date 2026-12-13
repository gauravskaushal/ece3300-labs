# ECE 3300 – Verilog Labs 3–12

Verilog designs for the Digilent **Nexys A7-100T** (Artix-7, `xc7a100tcsg324-1`), built in
Vivado 2020.2.

| Lab | Topic | Top module(s) |
|---|---|---|
| [Lab 3](lab3) | Combinational-circuit building blocks | `prior_encoder_test`, `first_sseg_driver_test`, `simple_calc_first_sseg` |
| [Lab 4](lab4) | Registers | `reg_file_application`, `accumulator` |
| [Lab 5](lab5) | Seven-segment display driver | `first_sseg_driver_test`, `sseg_driver_test`, `counter_application` |
| [Lab 6](lab6) | Stopwatch | `stopwatch` |
| [Lab 7](lab7) | Finite state machines (simulation only) | `dual_sequence_detector`, `even_odd_conseq00`, `conseq_sequence` |
| [Lab 8](lab8) | Parking lot occupancy counter | `parking_lot_counter` |
| [Lab 9](lab9) | Vending machine | `vending_machine` |
| [Lab 10](lab10) | Morse decoder | `morse_application` |
| [Lab 11](lab11) | Morse code to ASCII | `morse_to_ascii` |
| [Lab 12](lab12) | Morse code terminal (UART) | `morse_terminal` |

## Repository layout

Each lab directory contains:

```
labN/
├── README.md       design description, modeling style, simulation results
├── src/            design sources (.v)
├── sim/            testbenches (*_tb.v)
├── images/         block and state diagrams
└── constraints/    labN.xdc (pin assignments; not used in Lab 7)
```

## Building a lab in Vivado

1. Create an RTL project for part `xc7a100tcsg324-1`.
2. Add every file in `src/` as design sources, `sim/` as simulation sources, and
   `constraints/labN.xdc` as constraints.
3. Right-click the top module for the part you want → **Set as Top**, then **Generate Bitstream**.
   In labs with several parts, all tops share one port list, so the same `.xdc` works for each.

## Simulating

Set a testbench as the simulation top (**Simulation Sources → sim_1 → Set as Top**) and run
**Run Behavioral Simulation**. Most testbenches are self-checking and print `PASS` / `FAIL`
lines and a final `ALL TESTS PASSED` in the Tcl Console. Long-running ones (Lab 6, Lab 12) need
**Run All**.
