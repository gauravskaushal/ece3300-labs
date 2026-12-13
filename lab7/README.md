# Lab 7 – Finite State Machines

Simulation-only lab (no board demo).

| FSM | Type | Detects |
|---|---|---|
| `dual_sequence_detector` | Mealy | 010 or 1001, overlapping allowed (video example 1) |
| `even_odd_conseq00` | Moore | odd number of 1s **and** at least two consecutive 0s received (video example 2) |
| `conseq_sequence` | Moore | the last three inputs were 111 or 000, overlapping allowed (Part 2) |

## Files

| Folder | Contents |
|---|---|
| `src/` | The three FSMs |
| `sim/` | One testbench per FSM |
| `images/` | State diagrams |

## Design

**`dual_sequence_detector`.** Each state stores the longest recent input suffix that is still a
prefix of 010 or 1001: START, `0`, `01`, `1`, `10`, `100`. Overlap falls out of the transitions,
e.g. after a detected 010 the machine goes to `10`, because `10` can still grow into 1001.
y = 1 on the transitions `01 –x=0→` and `100 –x=1→`.

| State | x = 0 → (y) | x = 1 → (y) |
|---|---|---|
| S_START | S_0 (0) | S_1 (0) |
| S_0 | S_0 (0) | S_01 (0) |
| S_01 | S_10 (**1**) | S_1 (0) |
| S_1 | S_10 (0) | S_1 (0) |
| S_10 | S_100 (0) | S_01 (0) |
| S_100 | S_0 (0) | S_01 (**1**) |

**`even_odd_conseq00`.** The state is the product of two facts: parity of the 1s received
(EVEN/ODD) and progress toward "00" (NONE, ONE0, SEEN). SEEN is permanent. y = 1 only in ODD_SEEN.

| State | x = 0 → | x = 1 → | y |
|---|---|---|---|
| EVEN_NONE (reset) | EVEN_ONE0 | ODD_NONE | 0 |
| EVEN_ONE0 | EVEN_SEEN | ODD_NONE | 0 |
| EVEN_SEEN | EVEN_SEEN | ODD_SEEN | 0 |
| ODD_NONE | ODD_ONE0 | EVEN_NONE | 0 |
| ODD_ONE0 | ODD_SEEN | EVEN_NONE | 0 |
| ODD_SEEN | ODD_SEEN | EVEN_SEEN | **1** |

**`conseq_sequence`.** Counts identical bits in a row (1, 2, 3+) separately for ones and zeros.
y = 1 in the two "3+" states.

| State | x = 0 → | x = 1 → | y |
|---|---|---|---|
| S0 (reset) | ZERO1 | ONE1 | 0 |
| ONE1 | ZERO1 | ONE2 | 0 |
| ONE2 | ZERO1 | ONE3 | 0 |
| ONE3 | ZERO1 | ONE3 | **1** |
| ZERO1 | ZERO2 | ONE1 | 0 |
| ZERO2 | ZERO3 | ONE1 | 0 |
| ZERO3 | ZERO3 | ONE1 | **1** |

## Diagrams

**dual_sequence_detector**

![dual_sequence_detector](images/dual_sequence_detector_state_diagram.png)

**even_odd_conseq00**

![even_odd_conseq00](images/even_odd_conseq00_state_diagram.png)

**conseq_sequence**

![conseq_sequence](images/conseq_sequence_state_diagram.png)

## Modeling style

All three use the standard **behavioral two-process FSM**: a clocked `always` for the state
register (asynchronous active-low reset), a combinational `always @(*)` `case` for the next
state, and an `assign` for the output. States are named with `localparam`. Keeping state memory,
next-state logic and output logic separate makes Moore vs. Mealy explicit: the Mealy output
equation reads `x`, the Moore ones only read `state_reg`.

## Simulation results

The two video testbenches apply exactly the x sequence from the video's table
(`#1` after each new input lets the Mealy output settle before it is printed).

**`dual_sequence_detector_tb`** – matches the video's y row at all 17 time steps
(0 0 0 1 0 1 0 1 1 0 0 0 1 0 1 0 0).
```
time 0:  x = 0   y = 0
time 1:  x = 0   y = 0
time 2:  x = 1   y = 0
time 3:  x = 0   y = 1
time 4:  x = 1   y = 0
time 5:  x = 0   y = 1
time 6:  x = 0   y = 0
time 7:  x = 1   y = 1
time 8:  x = 0   y = 1
time 9:  x = 0   y = 0
time 10:  x = 0   y = 0
time 11:  x = 1   y = 0
time 12:  x = 0   y = 1
time 13:  x = 0   y = 0
time 14:  x = 1   y = 1
time 15:  x = 1   y = 0
time 16:  x = 0   y = 0
```

**`even_odd_conseq00_tb`** – matches the video's y row at times 1–14. The video shows y = 1 at
times 15 and 16, but by the time-14 input eight 1s have been received (an even count), so by the
problem statement y must be 0 there; the design follows the problem statement.
```
time 0:  x = 1   y = 0
time 1:  x = 1   y = 0
time 2:  x = 1   y = 0
time 3:  x = 0   y = 0
time 4:  x = 1   y = 0
time 5:  x = 0   y = 0
time 6:  x = 0   y = 0
time 7:  x = 0   y = 0
time 8:  x = 1   y = 0
time 9:  x = 1   y = 1
time 10:  x = 0   y = 0
time 11:  x = 0   y = 0
time 12:  x = 0   y = 0
time 13:  x = 1   y = 0
time 14:  x = 1   y = 1
time 15:  x = 0   y = 0
time 16:  x = 0   y = 0
```

**`conseq_sequence_tb`** – input 110111001100001011111000. y rises after the third identical bit
of each run (after 111, during 0000, during 11111, and after the final 000).
```
x = 1   y = 0
x = 1   y = 0
x = 0   y = 0
x = 1   y = 0
x = 1   y = 0
x = 1   y = 1
x = 0   y = 0
x = 0   y = 0
x = 1   y = 0
x = 1   y = 0
x = 0   y = 0
x = 0   y = 0
x = 0   y = 1
x = 0   y = 1
x = 1   y = 0
x = 0   y = 0
x = 1   y = 0
x = 1   y = 0
x = 1   y = 1
x = 1   y = 1
x = 1   y = 1
x = 0   y = 0
x = 0   y = 0
x = 0   y = 1
```

All three FSMs were also checked against a reference model on thousands of random inputs
(no mismatches).

### Vivado simulator screenshots

`dual_sequence_detector_tb` (Mealy):

![sim_dual_sequence_detector_wave.png](images/sim_dual_sequence_detector_wave.png)

`even_odd_conseq00_tb` (Moore):

![sim_even_odd_conseq00_wave.png](images/sim_even_odd_conseq00_wave.png)

`conseq_sequence_tb` (Moore):

![sim_conseq_sequence_wave.png](images/sim_conseq_sequence_wave.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `dual_sequence_detector` | 0 | 0 | 0 |
| `even_odd_conseq00` | 0 | 0 | 0 |
| `conseq_sequence` | 0 | 0 | 0 |

Each detector was synthesized as its own top module. Lab 7 has no board demo, so there is no constraints file and no implementation run. No warnings came up, so nothing had to be resolved.
