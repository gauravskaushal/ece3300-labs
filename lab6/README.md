# Lab 6 – Stopwatch

Top module: `stopwatch`. Displays MM.SS.FF (minutes, seconds, hundredths) on the six
rightmost digits. Center button = start / pause / resume, CPU RESET = clear.

## Files

| Folder | Contents |
|---|---|
| `src/` | `stopwatch.v` (written for this lab); `sseg_driver.v`, `mux_8x1_6bit.v` (from Lab 5); `button.v` (modified, as in Lab 4); `BCD_counter.v`, `mod_counter_parameter.v`, `timer_parameter.v`, `udl_counter.v`, `decoder_generic.v`, `hex2sseg.v` (starter, unchanged) |
| `sim/` | `stopwatch_tb.v` |
| `images/` | Block and state diagrams |
| `constraints/` | `lab6.xdc` |

## Design

- **Time base.** `timer_parameter` with `FINAL_VALUE = 999_999` produces `tick` every
  1,000,000 clocks = 10 ms. Its `enable` is the `running` flip-flop, so pausing freezes the
  partial interval as well.
- **Start/pause.** The Center button's pulse toggles `running`; CPU RESET clears it and all
  counters.
- **Counter chain.** Six counters: hundredths ones/tens, seconds ones/tens, minutes ones/tens.
  The 0–9 digits use `BCD_counter`; the tens of seconds and tens of minutes count 0–5 with
  `mod_counter_parameter #(5)`. Each counter is enabled only when `tick` is high **and** every
  lower counter is at its maximum (`done`). This is the same cascade as the starter's
  `multi_decade_counter`, written out explicitly because two of the stages are mod-6.
  After 59:59.99 it wraps to 00:00.00.
- **Display.** `sseg_driver` digits 5–0 show M1 M0 S1 S0 F1 F0; the decimal points after M0 and
  S0 give the MM.SS.FF format.

## Diagrams

**stopwatch**

![stopwatch](images/stopwatch_block_diagram.png)

## Modeling style

- **`stopwatch` – structural** instantiation of the counters, timer, button and driver, with
  **dataflow** `assign` statements for the cascade enables (`en_S0 = en_F1 & done_F1`, …),
  which makes the carry chain easy to follow.
- **`running` – behavioral** toggle flip-flop.
- **Counters and timer – behavioral two-process** (starter style).

## Simulation results

**`sim/stopwatch_tb.v`** shortens the time base with `defparam` (`TIMER.FINAL_VALUE = 9`, one
hundredth every 10 clocks) and decodes the display. It checks: stopped after reset, start,
pause at 00.59.99, nothing changes while paused, the minute rollover to 01.00.00, the full
59.59.99 → 00.00.00 wrap, and reset. The start/pause pulse is applied with `force`, as in Lab 4.
In Vivado use **Run All**; it simulates about 36 ms.
```
-- after reset, not running --
PASS  display = 00.00.00
PASS  display = 00.00.00
-- start, run to 00.59.99, pause --
PASS  display = 00.59.99
-- paused: time must not change --
PASS  display = 00.59.99
-- resume for one tick: minute rolls over --
PASS  display = 01.00.00
-- run to 59.59.99 and wrap to 00.00.00 --
PASS  display = 59.59.99
PASS  display = 00.00.00
-- reset --
PASS  display = 00.00.00
ALL TESTS PASSED
```

### Vivado simulator screenshots

`stopwatch_tb` output in the Vivado Tcl console. The waveform covers 36 ms of 100 MHz clock, so it is too dense to read and the printed checks are shown instead:

![sim_console.png](images/sim_console.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `stopwatch` | 0 | 0 | 1 |

```
WARNING: [Synth 8-6901] identifier 'BITS' is used before its declaration [mod_counter_parameter.v:8]
```
`mod_counter_parameter.v` is starter code. It uses `BITS` for the width of the `Q` port, but declares `BITS` (`$clog2(FINAL_VALUE)`) inside the module body, after the port list. Vivado still works out the width correctly: the simulation shows every digit counting through its full range. So this is a warning about coding style, not a functional problem. The starter file was left unchanged so that it stays the same as the course version.
