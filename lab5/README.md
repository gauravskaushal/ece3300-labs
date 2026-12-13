# Lab 5 – Seven-Segment Display Driver

| Part | Top module | What it does |
|---|---|---|
| 1 | `first_sseg_driver_test` | Timer + 3-bit counter scan the Lab 3 driver: all 8 digits show 7…0 |
| 2 | `sseg_driver_test` | Full 8-digit driver: SW7–0 enable digits, SW15–8 enable decimal points |
| 3 | `counter_application` | Up/down/load 8-bit counter shown in decimal on 3 digits |

## Files

| Folder | Contents |
|---|---|
| `src/` | `first_sseg_driver_test.v`, `mux_8x1_6bit.v`, `sseg_driver.v`, `sseg_driver_test.v`, `counter_application.v` (written for this lab); `first_sseg_driver.v`, `bin2bcd.v`, `add_3.v` (from earlier labs); `button.v` (modified, as in Lab 4); `timer_parameter.v`, `udl_counter.v`, `decoder_generic.v`, `hex2sseg.v` (starter, unchanged) |
| `sim/` | One testbench per part |
| `images/` | Block and state diagrams |
| `constraints/` | `lab5.xdc` – shared by all three parts |

## Design

**Refresh rate (Part 1).** `timer_parameter` with `FINAL_VALUE = 49_999` pulses `done` once
every 50,000 clocks (0.5 ms at 100 MHz). Each pulse advances a 3-bit `udl_counter`, so all eight
digits are refreshed every 4 ms (250 Hz): fast enough to look steady, slow enough to avoid
ghosting. 49,999 is not a power of two, which avoids the `$clog2` sizing issue in
`timer_parameter` described in the lab hints.

**`sseg_driver` (Part 2).** Each digit has a 6-bit input `{enable, hex[3:0], dp}`. The same
3-bit scan counter drives the select of `mux_8x1_6bit` and the 3-to-8 anode decoder, so the
digit being lit and the data being shown always match. Bit 5 is the decoder enable (0 = digit
off) and bit 0 goes straight to the active-low DP pin.

**`counter_application` (Part 3).** Up and Down each go through `button` (one pulse per press).
`up = up_pulse & ~down_pulse` (Down wins if both are pressed), `enable = up_pulse | down_pulse |
btnC`, and Center loads SW7–0. Load does not need edge detection because loading the same value
repeatedly is harmless. `bin2bcd` converts the 8-bit count for digits 2–0.

## Diagrams

**Part 1 – first_sseg_driver_test**

![Part 1 – first_sseg_driver_test](images/part1_block_diagram.png)

**Part 2 – sseg_driver**

![Part 2 – sseg_driver](images/sseg_driver_block_diagram.png)

**Part 2 – sseg_driver_test**

![Part 2 – sseg_driver_test](images/part2_test_block_diagram.png)

**Part 3 – counter_application**

![Part 3 – counter_application](images/part3_block_diagram.png)

## Modeling style

- **Tops and `sseg_driver` – structural**, mirroring the lab's block diagram.
- **`mux_8x1_6bit` – behavioral** `case` statement: the clearest description of a wide mux.
- **Timer and counter – behavioral two-process** (starter style).
- **Control glue – dataflow** (`assign` for `up` and `enable`).

## Simulation results

The display testbenches set the scan timer to `FINAL_VALUE = 9` with `defparam` so a full scan
takes 80 clocks, and they decode the segments of whichever digit is lit.

**Part 1 – `sim/first_sseg_driver_test_tb.v`** – checks every digit shows its own index and
that only one anode is ever low.
```
Digits lit: 11111111
Display:    7 6 5 4 3 2 1 0
Only one digit is on at any moment
ALL TESTS PASSED
```

**Part 2 – `sim/sseg_driver_test_tb.v`** – checks which digits and decimal points are lit for
several switch patterns.
```
PASS  SW = 0000000000000000  digits lit = 00000000  dots on = 00000000
PASS  SW = 0000000000000001  digits lit = 00000001  dots on = 00000000
PASS  SW = 0000000010001001  digits lit = 10001001  dots on = 00000000
PASS  SW = 0000100010001001  digits lit = 10001001  dots on = 00001000
PASS  SW = 0000000011111111  digits lit = 11111111  dots on = 00000000
PASS  SW = 1111111111111111  digits lit = 11111111  dots on = 11111111
ALL TESTS PASSED
```

**Part 3 – `sim/counter_application_tb.v`** – follows the lab's demo sequence, including wrap
around in both directions and Up + Down together. Button pulses are applied with `force` on the
debounced pulse signals, as in Lab 4.
```
PASS  after reset: display = 0
PASS  switches only: display = 0
PASS  load 250: display = 250
PASS  up x5: display = 255
PASS  up wraps: display = 0
PASS  down wraps: display = 255
PASS  load 9: display = 9
PASS  down: display = 8
PASS  up+down together: display = 7
PASS  reset: display = 0
ALL TESTS PASSED
```

### Vivado simulator screenshots

`first_sseg_driver_test_tb`: `AN` scans the eight digits. The testbench's `shown` array fills in one digit at a time (X = not yet seen):

![sim_first_sseg_driver_test_wave.png](images/sim_first_sseg_driver_test_wave.png)

`sseg_driver_test_tb`: each SW pattern, with the enabled digits (`lit`) and decimal points (`dots`) the testbench saw:

![sim_sseg_driver_test_wave.png](images/sim_sseg_driver_test_wave.png)

`counter_application_tb`: load, count up/down and wrap-around. `value` is the number decoded from the display:

![sim_counter_application_wave.png](images/sim_counter_application_wave.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `first_sseg_driver_test` | 0 | 0 | 0 |
| `sseg_driver_test` | 0 | 0 | 0 |
| `counter_application` | 0 | 0 | 0 |

No warnings came up, so nothing had to be resolved.
