# Lab 12 – Morse Code Terminal

Top module: `morse_terminal`. Lab 11 with the FIFO replaced by a UART: each decoded character
is sent over the board's USB-UART to a terminal on the PC (9600 baud, 8N1).

| Control | Function |
|---|---|
| Center | Morse key |
| CPU RESET | reset |
| Digit 7 / digits 6–2 / digits 1–0 | symbol count / symbols / last character sent (hex) |
| `UART_TX` (pin D4) | serial output to the PC |

## Files

| Folder | Contents |
|---|---|
| `src/` | `morse_terminal.v` (written for this lab); `uart.v` (starter, FIFO IP replaced – see below); `uart_tx.v`, `uart_rx.v`, `timer_input.v` (starter, unchanged); all Lab 11 modules |
| `sim/` | `morse_terminal_tb.v` |
| `images/` | Block and state diagrams |
| `constraints/` | `lab12.xdc` |

## Design

- Same datapath as Lab 11; the ROM output is written into the UART with `wr_uart` instead of a FIFO.
- **Baud rate.** `TIMER_FINAL_VALUE = 650`: the UART samples 16 times per bit, so the tick
  rate must be 16 × 9600 = 153,600 Hz; 100 MHz / 153,600 ≈ 651 clocks, i.e. the timer counts
  0–650.
- `rd_uart` = 0 and the receiver input `rx` = 1 (idle), because only transmission is used.
- `last_char` stores the most recent character written, for the display.

**Change to the starter `uart.v`.** The starter instantiated Vivado's `fifo_generator_0` IP.
It was replaced by the Lab 11 `fifo` module (same role and connections, first-word-fall-through),
so the project builds without generating IP.

## Diagrams

**Block diagram – morse_terminal**

![Block diagram – morse_terminal](images/morse_terminal_block_diagram.png)

**Transmit path inside uart**

![Transmit path inside uart](images/uart_tx_path_block_diagram.png)

## Modeling style

- **UART – behavioral FSMD** (starter): state register + datapath registers, with a
  combinational next-state/datapath block.
- **Top – structural**, matching the lab figure.

## Simulation results

**`sim/morse_terminal_tb.v`** keys "SOS" and a word gap, and uses a second `uart_rx` as the PC to
decode the `UART_TX` line at 9600 baud. The characters arrive about 1.04 ms apart, which is the
length of one 10-bit frame at 9600 baud. In Vivado use **Run All** (about 5 ms simulated).
```
1002555000: terminal received 'S' (hex 53)
2044155000: terminal received 'O' (hex 4f)
3085755000: terminal received 'S' (hex 53)
4127355000: terminal received ' ' (hex 20)
```

### Vivado simulator screenshots

`morse_terminal_tb`: `UART_TX` sends a frame for each character. `received` is the byte decoded by the testbench's UART receiver (53, 4f, 53, 20 = "SOS "):

![sim_morse_terminal_wave.png](images/sim_morse_terminal_wave.png)

Vivado Tcl console: the bytes the terminal received:

![sim_console.png](images/sim_console.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `morse_terminal` | 0 | 0 | 0 |

No warnings came up, so nothing had to be resolved.
