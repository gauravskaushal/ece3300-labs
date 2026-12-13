# Lab 3 – Combinational-Circuit Building Blocks

Three designs built from combinational building blocks (priority encoder, decoder,
seven-segment converter, multiplexer) and the Lab 2 calculator.

| Part | Top module | What it does |
|---|---|---|
| 1 | `prior_encoder_test` | SW15–SW0 → 16×4 priority encoder → `hex2sseg` → one digit |
| 2 | `first_sseg_driver_test` | SW2–SW0 = X selects digit X and displays X |
| 3 | `simple_calc_first_sseg` | Lab 2 calculator → BCD → 4×1 mux → one of digits 4–6 |

## Files

| Folder | Contents |
|---|---|
| `src/` | `prior_encoder_test.v`, `first_sseg_driver.v`, `first_sseg_driver_test.v`, `simple_calc_first_sseg.v` (written for this lab); `lab2_calc.v` (Lab 2 calculator and its submodules); `priority_encoder_generic.v`, `decoder_generic.v`, `hex2sseg.v`, `mux_4x1_nbit.v` (starter code, unchanged) |
| `sim/` | One testbench per part |
| `images/` | Block and state diagrams |
| `constraints/` | `lab3.xdc` – one file for all three parts |

## Design

**Part 1 – priority encoder.** `priority_encoder_generic` (N = 16) outputs the index of the
highest switch that is up; `hex2sseg` converts it to the active-low segment pattern for digit 0.
With no switches up the encoder's `y` output is undefined, so its valid output `z` drives the
anode: the digit is blanked when nothing is pressed.

**Part 2 – `first_sseg_driver`.** A 3-to-8 `decoder_generic` turns `active_digit` into a
one-hot anode pattern (inverted, because the anodes are active-low) and `hex2sseg` converts
`num`. The starter decoder declares its output as `[0:7]`, so connecting it directly to
`AN[7:0]` would reverse the digit order; each output bit is therefore mapped to its anode
individually in a `generate` loop, so X = 0 lights the rightmost digit (AN0).

**Part 3 – calculator on the display.** `simple_calc` (Lab 2) already contains `bin2bcd`, so its
`result` is a 12-bit BCD value. `mux_4x1_nbit` selects the ones, tens or hundreds digit using
SW9–SW8, and `first_sseg_driver` shows it on digit `{1, SW9, SW8}` (digits 4–7; the fourth
mux input is 0). LED14 = carry out, LED15 = signed overflow.

**Part 2 question.** If X changed 30 or more times per second, persistence of vision would make
all eight digits appear lit at once, each showing its own number – the principle behind a
time-multiplexed display driver (Lab 5).

**Board I/O.** All three tops share the same port list (`SW[15:0]`, `sseg`, `AN`, `DP`,
`LED[15:14]`; unused outputs are tied off), so a single constraints file serves every part.

## Diagrams

**Part 1 – prior_encoder_test**

![Part 1 – prior_encoder_test](images/part1_block_diagram.png)

**Part 2 – first_sseg_driver and its test system**

![Part 2 – first_sseg_driver and its test system](images/part2_block_diagram.png)

**Part 3 – simple_calc_first_sseg**

![Part 3 – simple_calc_first_sseg](images/part3_block_diagram.png)

## Modeling style

- **Top modules – structural.** Each top instantiates and wires tested building blocks, so the
  Verilog mirrors the lab's block diagrams and each block can be verified on its own.
- **Leaf blocks – behavioral.** The starter encoder, decoder, mux and `hex2sseg` use
  `always`/`case` descriptions, which are the clearest way to write truth tables.
- **Lab 2 arithmetic – structural/gate level.** The adder/subtractor and the carry-save array
  multiplier are built from full-adder cells, because Lab 2 required those specific architectures.
- **Small glue logic – dataflow** (`assign`), e.g. anode inversion and the LED outputs.

## Simulation results

All testbenches are self-checking: each prints `PASS`/`FAIL` per case and a final summary.

**Part 1 – `sim/prior_encoder_test_tb.v`** walks a single 1 through all 16 switches and checks
several multi-switch patterns plus the no-switch case.
```
PASS  no switches: digit off
PASS  SW = 0000000000000001  shows 0
PASS  SW = 0000000000000010  shows 1
PASS  SW = 0000000000000100  shows 2
PASS  SW = 0000000000001000  shows 3
PASS  SW = 0000000000010000  shows 4
PASS  SW = 0000000000100000  shows 5
PASS  SW = 0000000001000000  shows 6
PASS  SW = 0000000010000000  shows 7
PASS  SW = 0000000100000000  shows 8
PASS  SW = 0000001000000000  shows 9
PASS  SW = 0000010000000000  shows a
PASS  SW = 0000100000000000  shows b
PASS  SW = 0001000000000000  shows c
PASS  SW = 0010000000000000  shows d
PASS  SW = 0100000000000000  shows e
PASS  SW = 1000000000000000  shows f
PASS  SW = 0000001000001001  shows 9
PASS  SW = 1000001000001001  shows f
PASS  SW = 0001001000001001  shows c
PASS  SW = 1111111111111111  shows f
ALL TESTS PASSED
```

**Part 2 – `sim/first_sseg_driver_test_tb.v`** checks that X = 0…7 lights only digit X with value X.
```
PASS  X = 0  AN = 11111110  digit 0 shows 0
PASS  X = 1  AN = 11111101  digit 1 shows 1
PASS  X = 2  AN = 11111011  digit 2 shows 2
PASS  X = 3  AN = 11110111  digit 3 shows 3
PASS  X = 4  AN = 11101111  digit 4 shows 4
PASS  X = 5  AN = 11011111  digit 5 shows 5
PASS  X = 6  AN = 10111111  digit 6 shows 6
PASS  X = 7  AN = 01111111  digit 7 shows 7
ALL TESTS PASSED
```

**Part 3 – `sim/simple_calc_first_sseg_tb.v`** reads the ones, tens and hundreds digits through
SW9–SW8 for each case and checks the number and the carry/overflow LEDs.
```
PASS  op = 10  X = 15  Y = 15  shows 225  LED15 = 0  LED14 = 1
PASS  op = 10  X = 12  Y = 9  shows 108  LED15 = 1  LED14 = 1
PASS  op = 00  X = 9  Y = 7  shows 0  LED15 = 0  LED14 = 1
PASS  op = 00  X = 5  Y = 3  shows 8  LED15 = 1  LED14 = 0
PASS  op = 00  X = 2  Y = 3  shows 5  LED15 = 0  LED14 = 0
PASS  op = 01  X = 9  Y = 4  shows 5  LED15 = 1  LED14 = 1
PASS  op = 01  X = 4  Y = 9  shows 5  LED15 = 1  LED14 = 0
PASS  op = 01  X = 7  Y = 7  shows 0  LED15 = 0  LED14 = 1
ALL TESTS PASSED
```

### Vivado simulator screenshots

`prior_encoder_test_tb`: each switch from SW0 to SW15 in turn, then mixed patterns; `sseg` changes to the code for the highest switch that is on:

![sim_prior_encoder_test_wave.png](images/sim_prior_encoder_test_wave.png)

`first_sseg_driver_test_tb`: X = 0–7 selects one anode at a time (`AN`) and shows that digit:

![sim_first_sseg_driver_test_wave.png](images/sim_first_sseg_driver_test_wave.png)

`simple_calc_first_sseg_tb`: the testbench decodes the three digits (`hundreds`, `tens`, `ones`) for each operation. They are X until the first check:

![sim_simple_calc_first_sseg_wave.png](images/sim_simple_calc_first_sseg_wave.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `prior_encoder_test` | 0 | 0 | 0 |
| `first_sseg_driver_test` | 0 | 0 | 0 |
| `simple_calc_first_sseg` | 0 | 0 | 0 |

No warnings came up, so nothing had to be resolved.
