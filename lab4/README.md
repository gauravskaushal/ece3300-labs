# Lab 4 – Registers

| Part | Top module | What it does |
|---|---|---|
| 1 | `reg_file_application` | 128 × 4 register file: write with SW10–4 / SW3–0 / Down button, read back on the display |
| 2 | `accumulator` | Each Down press stores Q ± X (SW3–0, SW15 = subtract) |

## Files

| Folder | Contents |
|---|---|
| `src/` | `reg_file.v`, `reg_file_application.v`, `accumulator.v` (written for this lab); `button.v`, `simple_register_load.v` (starter, modified – see below); `adder_subtractor.v`, `rca_nbit.v`, `full_adder.v`, `half_adder.v`, `decoder_generic.v`, `hex2sseg.v` (starter, unchanged) |
| `sim/` | `reg_file_tb.v`, `accumulator_tb.v` |
| `images/` | Block and state diagrams |
| `constraints/` | `lab4.xdc` – shared by both parts |

## Design

**`reg_file` (N = 7, BITS = 4).** 2^N `simple_register_load` registers are created in a
`generate` loop. The write decoder (`decoder_generic`, enabled by WE) asserts `load` on
exactly one register. The read decoder enables exactly one tri-state buffer per row onto the
shared `data_r` bus; all other rows drive `Z`.

**`reg_file_application`.** SW10–SW4 carry one address; SW15 decides which address register it
updates: SW15 = 1 stores it as the read address, SW15 = 0 as the write address, and the other
keeps its last value. The Down button (through `button`) is WE, SW3–SW0 is the data, and the
read data is shown on digit 0.

**`accumulator`.** The register output Q feeds back into `adder_subtractor`
(x = Q, y = SW3–0, `add_n` = SW15); a Down press loads the sum into the register.
CPU RESET (`btn_reset_n`) clears it.

**Changes to the starter code**
- `button.v` – the starter shift register sampled the button every clock, which is far faster
  than the button bounces, so one press produced several pulses. A free-running 18-bit counter
  now makes a `tick` about every 2.6 ms and the shift register only samples on that tick. The
  output is still a single one-clock pulse.
- `simple_register_load.v` – added an asynchronous active-low `reset_n` (the accumulator needs a
  reset). The register file ties it to 1.

**Flip-flop count (Part 1 question).** 512 come from the register file (128 × 4); the two 7-bit
address registers add 14 and the button circuit adds 21 (18-bit counter + 3-bit shift register),
547 in total. Vivado's utilization report confirms 547 flip-flops (see Synthesis warnings below).

## Diagrams

**reg_file (decoders, registers and tri-state read bus)**

![reg_file (decoders, registers and tri-state read bus)](images/reg_file_block_diagram.png)

**Part 1 – reg_file_application**

![Part 1 – reg_file_application](images/reg_file_application_block_diagram.png)

**Part 2 – accumulator**

![Part 2 – accumulator](images/accumulator_block_diagram.png)

## Modeling style

- **Register file – structural with `generate`.** One register and one tri-state buffer per
  row is a direct copy of the textbook register-file diagram, and `generate` scales it to 128
  rows without repeating code.
- **Registers – behavioral, two-process.** The starter's state-register + next-state style
  (`always @(posedge clk)` for Q_reg, `always @(*)` for Q_next) keeps sequential and
  combinational logic separate.
- **Tri-state read – dataflow** (`assign data_r = sel ? Q : Z`). Vivado converts these
  internal tri-states into multiplexer logic during synthesis.

## Simulation results

**`sim/reg_file_tb.v`** writes `i mod 16` into all 128 rows and reads every row back, then
checks the demo values, that nothing is written with WE = 0, and that a write only takes effect
at the clock edge.
```
Wrote address i <- (i mod 16) to all 128 rows and read them back
address 5   = 9
address 100 = a
With WE = 0 the write is ignored: address 5 still = 9
Before the clock edge, address 6 = 6 (old value)
After the clock edge,  address 6 = e (new value)
ALL TESTS PASSED
```

**`sim/accumulator_tb.v`** – the real button circuit needs about 0.8 s of simulated time per
press, so the testbench drives the debounced `load` pulse directly with `force`/`release`
(the button itself is unchanged from the hardware build).
```
After reset display = 0
PASS  SW15 = 0  X = 5  display = 5
PASS  SW15 = 0  X = 5  display = a
PASS  SW15 = 0  X = 5  display = f
PASS  SW15 = 1  X = 3  display = c
PASS  SW15 = 1  X = 3  display = 9
PASS  SW15 = 0  X = 9  display = 2
PASS  value holds at 2 with no press
PASS  reset clears to 0
ALL TESTS PASSED
```

### Vivado simulator screenshots

`reg_file_tb`: writes all 128 rows and reads them back, then runs the WE = 0 and clock-edge checks at the end:

![sim_reg_file_wave.png](images/sim_reg_file_wave.png)

`accumulator_tb`: SW changes for each add/subtract step and `sseg` follows the running total:

![sim_accumulator_wave.png](images/sim_accumulator_wave.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `reg_file_application` | 0 | 0 | 0 |
| `accumulator` | 0 | 0 | 3 |

`accumulator` gives three warnings, all from the same line (`accumulator.v:23`):
```
WARNING: [Synth 8-7071] port 'c_out' of module 'adder_subtractor' is unconnected for instance 'AS'
WARNING: [Synth 8-7071] port 'overflow' of module 'adder_subtractor' is unconnected for instance 'AS'
WARNING: [Synth 8-7023] instance 'AS' of module 'adder_subtractor' has 6 connections declared, but only 4 given
```
The starter `adder_subtractor` has carry-out and overflow outputs, but the accumulator only shows a 4-bit result that wraps around, so those two outputs are left unconnected on purpose. Vivado just removes the unused logic. These warnings were left as they are because they are expected and change nothing.

**Utilization (`reg_file_application`):** 547 slice registers (all flip-flops) and 545 slice LUTs, taken from Vivado's `report_utilization`. 547 is the estimate above exactly.
