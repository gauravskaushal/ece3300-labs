# Lab 9 – Vending Machine

Top module: `vending_machine`. Item price 25¢; accepts nickels, dimes and quarters and returns
change.

| Control | Function |
|---|---|
| Left / Center / Right | nickel / dime / quarter |
| Down | item taken |
| CPU RESET | reset |
| Digits 5–4 | amount inserted |
| Digits 1–0 | change due (only while dispensing) |
| LED0 / LED1 / LED2 / LED15 | return 5¢ / return 10¢ / return 20¢ / dispense |

## Files

| Folder | Contents |
|---|---|
| `src/` | `vending_fsm.v`, `vending_machine.v` (written for this lab); `sseg_driver.v`, `mux_8x1_6bit.v`, `udl_counter.v` (from earlier labs); `button.v`, `edge_detector.v`, `debouncer_delayed.v`, `debouncer_delayed_fsm.v`, `timer_parameter.v`, `decoder_generic.v`, `hex2sseg.v` (starter, unchanged) |
| `sim/` | `vending_fsm_tb.v` |
| `images/` | Block and state diagrams |
| `constraints/` | `lab9.xdc` |

## Design

**`vending_fsm` (Moore).** States S0, S5, S10, S15, S20 hold the amount inserted below 25¢.
A coin that reaches 25¢ or more moves to a dispense state named after the change owed:
D0, D5, D10, D15, D20. In a dispense state `dispense` = 1 and the return-coin outputs are set;
coins are ignored until `item_taken`, which returns to S0. If several coin pulses arrive in the
same clock, quarter has priority, then dime, then nickel.

| State | nickel → | dime → | quarter → | item_taken → | Outputs = 1 |
|---|---|---|---|---|---|
| S0 (reset) | S5 | S10 | D0 | – | – |
| S5 | S10 | S15 | D5 | – | – |
| S10 | S15 | S20 | D10 | – | – |
| S15 | S20 | D0 | D15 | – | – |
| S20 | D0 | D5 | D20 | – | – |
| D0 | – | – | – | S0 | dispense |
| D5 | – | – | – | S0 | dispense, r5 |
| D10 | – | – | – | S0 | dispense, r10 |
| D15 | – | – | – | S0 | dispense, r5, r10 |
| D20 | – | – | – | S0 | dispense, r20 |

The FSM also outputs the amount inserted and the change (decoded from the state) for the display;
the top splits them into tens and ones with `/ 10` and `% 10`.

**Inputs.** Each button uses the starter `button` (debouncer + edge detector), giving one
pulse per press.

## Diagrams

**State diagram – vending_fsm**

![State diagram – vending_fsm](images/vending_fsm_state_diagram.png)

**Block diagram – vending_machine**

![Block diagram – vending_machine](images/vending_machine_block_diagram.png)

## Modeling style

- **FSM – behavioral two-process**; outputs depend only on `state_reg` (Moore), decoded with
  `assign` for the control outputs and a `case` for the displayed amounts. A Moore machine keeps
  the dispense and change outputs stable for as long as the machine waits for `item_taken`.
- **Top – structural.**

## Simulation results

**`sim/vending_fsm_tb.v`** inserts coins with one-clock pulses and prints the outputs before
each `item_taken`. It covers every way of reaching each dispense state used in the demo
(25 exact three ways, 30, 35, 40, 45, and 30 with three dimes).
```
inserted = 25  change = 0  dispense = 1  r5 = 0  r10 = 0  r20 = 0
inserted = 25  change = 0  dispense = 1  r5 = 0  r10 = 0  r20 = 0
inserted = 25  change = 0  dispense = 1  r5 = 0  r10 = 0  r20 = 0
inserted = 30  change = 5  dispense = 1  r5 = 1  r10 = 0  r20 = 0
inserted = 35  change = 10  dispense = 1  r5 = 0  r10 = 1  r20 = 0
inserted = 40  change = 15  dispense = 1  r5 = 1  r10 = 1  r20 = 0
inserted = 45  change = 20  dispense = 1  r5 = 0  r10 = 0  r20 = 1
inserted = 30  change = 5  dispense = 1  r5 = 1  r10 = 0  r20 = 0
```

The full system (debounced buttons shortened by `defparam`) was also simulated, including a
coin pressed while dispensing, which is correctly ignored.

### Vivado simulator screenshots

`vending_fsm_tb`: coin pulses (`c5`, `c10`, `c25`), `dispense`, the change-return outputs and the `inserted`/`change` totals (hex):

![sim_vending_fsm_wave.png](images/sim_vending_fsm_wave.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `vending_machine` | 0 | 0 | 0 |

No warnings came up, so nothing had to be resolved.
