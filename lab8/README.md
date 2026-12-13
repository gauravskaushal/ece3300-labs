# Lab 8 – Parking Lot Occupancy Counter

Top module: `parking_lot_counter`. Left button = sensor **a** (outside), Right button =
sensor **b** (inside). A car entering adds 1, a car leaving subtracts 1; pedestrians and cars
that back out are ignored. LED1/LED0 show a/b.

## Files

| Folder | Contents |
|---|---|
| `src/` | `parking_lot_fsm.v`, `parking_lot_counter.v` (written for this lab); `sseg_driver.v`, `mux_8x1_6bit.v`, `bin2bcd.v`, `add_3.v` (from earlier labs); `debouncer_delayed.v`, `debouncer_delayed_fsm.v`, `timer_parameter.v`, `udl_counter.v`, `decoder_generic.v`, `hex2sseg.v` (starter, unchanged) |
| `sim/` | `parking_lot_fsm_tb.v` |
| `images/` | Block and state diagrams |
| `constraints/` | `lab8.xdc` |

## Design

- Each button goes through the starter `debouncer_delayed` (output changes only after the
  input is stable for 20 ms).
- `parking_lot_fsm` follows the sensor sequence ab = 10 → 11 → 01 → 00 (enter) or
  01 → 11 → 10 → 00 (exit). Holding the same value keeps the state, stepping back one step is
  allowed, anything else returns to IDLE.
- `car_enter` / `car_exit` are **Mealy** outputs: 1 only in ENTER3 / EXIT3 while ab = 00, and the
  next state is IDLE, so each is a single-clock pulse.
- The pulse enables an 8-bit `udl_counter` (up for enter, down for exit). The count is not
  decremented at 0 or incremented at 255. `bin2bcd` + `sseg_driver` display it.

| State | ab = 00 | ab = 10 | ab = 11 | ab = 01 |
|---|---|---|---|---|
| IDLE | IDLE | ENTER1 | IDLE | EXIT1 |
| ENTER1 | IDLE | ENTER1 | ENTER2 | IDLE |
| ENTER2 | IDLE | ENTER1 | ENTER2 | ENTER3 |
| ENTER3 | IDLE, **car_enter = 1** | IDLE | ENTER2 | ENTER3 |
| EXIT1 | IDLE | IDLE | EXIT2 | EXIT1 |
| EXIT2 | IDLE | EXIT3 | EXIT2 | EXIT1 |
| EXIT3 | IDLE, **car_exit = 1** | EXIT3 | EXIT2 | IDLE |

## Diagrams

**State diagram – parking_lot_fsm**

![State diagram – parking_lot_fsm](images/parking_lot_fsm_state_diagram.png)

**Block diagram – parking_lot_counter**

![Block diagram – parking_lot_counter](images/parking_lot_counter_block_diagram.png)

## Modeling style

- **FSM – behavioral two-process** with `localparam` state names; the Mealy outputs are
  `assign` statements so it is clear they depend on both state and inputs.
- **Top – structural**: debouncers → FSM → counter → BCD → display.

## Simulation results

**`sim/parking_lot_fsm_tb.v`** applies five sensor sequences, holding each value for 3 clocks:
1. car enters (10, 11, 01, 00) → one `car_enter` pulse
2. car exits (01, 11, 10, 00) → one `car_exit` pulse
3. pedestrian (10, 00) → no pulse
4. car backs out (10, 11, 10, 00) → no pulse
5. car hesitates then enters (10, 11, 01, 11, 01, 00) → one `car_enter` pulse

In simulation exactly three single-clock pulses occur, in the order car_enter, car_exit,
car_enter, at the ends of sequences 1, 2 and 5.

The full system (with the real debouncers, shortened by `defparam`) was also simulated with
bouncing button presses: three entries, a pedestrian, an exit, a back-out and an exit at zero
gave a final count of 2 with no extra pulses.

### Vivado simulator screenshots

`parking_lot_fsm_tb`: sensors `a`/`b` for the five sequences. Single-clock pulses: `car_enter` at about 100 ns, `car_exit` at about 220 ns, `car_enter` at about 590 ns. The pedestrian and back-out sequences give no pulse:

![sim_parking_lot_fsm_wave.png](images/sim_parking_lot_fsm_wave.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `parking_lot_counter` | 0 | 0 | 0 |

No warnings came up, so nothing had to be resolved.
