# Lab 10 – Morse Decoder

| Part | Module | What it does |
|---|---|---|
| 1 | `morse_decoder` | Converts button timing into `dot`, `dash`, `lg` (letter gap) and `wg` (word gap) pulses |
| 2 | `morse_application` (top) | Shifts dots/dashes into a 5-bit register and counts symbols; shows both on the display |

Center button = Morse key, CPU RESET = clear. Leftmost digit = symbol count, rightmost five
digits = symbols (0 = dot, 1 = dash, newest on the right).

## Files

| Folder | Contents |
|---|---|
| `src/` | `morse_decoder.v`, `shift_register.v`, `morse_application.v` (written for this lab); `sseg_driver.v`, `mux_8x1_6bit.v` (from Lab 5); `button.v` (starter + missing `wire synch_noisy;` declaration added); `synchronizer.v`, `edge_detector.v`, `debouncer_delayed.v`, `debouncer_delayed_fsm.v`, `timer_parameter.v`, `udl_counter.v`, `decoder_generic.v`, `hex2sseg.v` (starter, unchanged) |
| `sim/` | `morse_decoder_tb.v` |
| `images/` | Block and state diagrams |
| `constraints/` | `lab10.xdc` |

## Design

**`morse_decoder`.** An internal timer ticks every `UNIT` + 1 clocks (50 ms with
`UNIT = 4_999_999`), and `units` counts ticks since `b` last changed (both reset on every edge
of `b`). A three-state FSM tracks IDLE, PRESS (button held) and GAP (released after a symbol):

| State | b = 1 | b = 0 |
|---|---|---|
| IDLE | → PRESS | stay |
| PRESS | stay | → GAP; output `dot` if units ≤ 1, `dash` if units ≥ 2 |
| GAP | → PRESS | stay; `lg` when units reaches 2; `wg` and → IDLE when units reaches 5 |

Standard Morse timing is dot = 1 unit, dash = 3, letter gap = 3, word gap = 7. The thresholds
sit halfway between the nominal lengths (the "use a range" hint) so that human timing errors
are tolerated. A first version used the exact boundaries; simulation showed a dash of exactly
3 units was read as a dot (the third tick coincided with the release), so the midpoints were
used instead. Every output is a one-clock pulse.

**`morse_application`.** Implements the lab's Part 2 diagram: `shift = dot ^ dash`,
`SI = dash`, a 5-bit shift register, and a 3-bit `udl_counter` enabled by `shift` that loads 0
when its value is 5. The button's `debounced` level is the decoder input `b`.

## Diagrams

**State diagram – morse_decoder**

![State diagram – morse_decoder](images/morse_decoder_state_diagram.png)

**Block diagram – morse_application (Part 2)**

![Block diagram – morse_application (Part 2)](images/morse_application_block_diagram.png)

## Modeling style

- **`morse_decoder` – behavioral.** The timer, unit counter and FSM share one module because the
  FSM's outputs are defined directly in terms of the unit count; a two-process FSM keeps next-state
  logic separate from the registers, and the outputs are Mealy `assign`s.
- **`shift_register` – behavioral** clocked `always`.
- **Top – structural**, matching the lab diagram.

## Simulation results

**`sim/morse_decoder_tb.v`** sets `UNIT = 9` (one unit = 10 clocks) and sends A (·−), B (−···),
C (−·−·), a word gap, then S (···) and a word gap, with nominal Morse timing.
```
315000: dot
715000: dash
915000: letter gap
1315000: dash
1515000: dot
1715000: dot
1915000: dot
2115000: letter gap
2515000: dash
2715000: dot
3115000: dash
3315000: dot
3515000: letter gap
3815000: word gap
4115000: dot
4315000: dot
4515000: dot
4715000: letter gap
5015000: word gap
```

The decoder was also run against 200 random letters with every duration varied by up to ±30 %:
all 527 dots and dashes were classified correctly. The full Part 2 system was simulated with
bouncing button presses and filled the shift register and counter as in the lab diagram.

### Vivado simulator screenshots

`morse_decoder_tb`: button `b` presses produce `dot`/`dash` pulses, then letter-gap (`lg`) and word-gap (`wg`) pulses:

![sim_morse_decoder_wave.png](images/sim_morse_decoder_wave.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `morse_application` | 0 | 0 | 0 |

No warnings came up, so nothing had to be resolved.
