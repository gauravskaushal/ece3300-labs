# Lab 11 – Morse Code to ASCII

Top module: `morse_to_ascii`. Decoded letters are converted to ASCII by a ROM lookup table and
pushed into a FIFO.

| Control | Function |
|---|---|
| Center | Morse key |
| Down | remove the front character from the FIFO |
| CPU RESET | reset |
| Digit 7 / digits 6–2 / digits 1–0 | symbol count / symbols / ASCII (hex) at the front of the FIFO (blank when empty) |
| LED0 / LED1 | FIFO empty / FIFO full |

## Files

| Folder | Contents |
|---|---|
| `src/` | `synch_rom.v`, `fifo.v`, `morse_to_ascii.v` (written for this lab); `morse_decoder.v` (Lab 10); `shift_register.v` (Lab 10 + `clear` input); `sseg_driver.v`, `mux_8x1_6bit.v`, `udl_counter.v` (earlier labs); `button.v` (starter + `wire synch_noisy;`); `moore_edge_detector.v`, `synchronizer.v`, `debouncer_delayed.v`, `debouncer_delayed_fsm.v`, `timer_parameter.v`, `decoder_generic.v`, `hex2sseg.v` (starter, unchanged) |
| `sim/` | `morse_to_ascii_tb.v` |
| `images/` | Block and state diagrams |
| `constraints/` | `lab11.xdc` |

## Design

Implements the lab figure: decoder → shift register + symbol counter → mux → synchronous ROM →
FIFO.

- **Red OR gate.** `clear = lg | wg` clears the shift register and loads 0 into the counter.
- **ROM: 256 × 8.** Address = `{symbol_count[2:0], symbol[4:0]}`, with the symbols right-aligned
  and the first symbol most significant (dash = 1). Example: A = ·− → count 2, bits 01 →
  `010_00001`. Address `111_00000` holds a space. Contents: A–Z, 0–9 and space; any other code
  returns `?`. `morse2ascii_lut.xlsx` was not in the starter files, so the table was built from
  the International Morse chart and written as a clocked `case` statement (no `.mem` file needed).
- **Timing with a synchronous ROM.** The address is stable for many clocks before a letter
  ends, so the ROM output already holds that letter when `lg`/`wg` fires. During `wg` the mux
  selects the space address, and one clock later (`wg_delayed`) the ROM outputs a space, which is
  written.
- **Write enable.** `~full & ((clear & (symbol_count != 0)) | wg_delayed)`. The `count != 0`
  term is needed because this decoder fires `lg` before `wg` at the end of a word; without it,
  an empty entry would be written at the word gap.
- **FIFO: 16 × 8**, first-word-fall-through (`dout` always shows the oldest character).
- **Unit length 150 ms** (`UNIT = 14_999_999`) instead of 50 ms, so letters can be keyed
  comfortably by hand: dot < 0.3 s, dash ≥ 0.3 s, letter gap 0.3 s, word gap 0.75 s.

## Diagrams

**Block diagram – morse_to_ascii**

![Block diagram – morse_to_ascii](images/morse_to_ascii_block_diagram.png)

## Modeling style

- **`synch_rom` – behavioral** `case` inside `always @(posedge clk)`: a registered lookup table
  that synthesis maps to ROM, and that is readable as a Morse → ASCII table.
- **`fifo` – behavioral**: memory written in its own clocked block, pointers and count in a
  second block with asynchronous reset.
- **Top – structural** with dataflow for the mux, OR gate and write enable, mirroring the figure.

## Simulation results

**`sim/morse_to_ascii_tb.v`** shortens all timers with `defparam`, keys "SOS" followed by a word
gap, then reads the FIFO until it is empty.
```
FIFO output: S  (hex 53)
FIFO output: O  (hex 4f)
FIFO output: S  (hex 53)
FIFO output:    (hex 20)
```

A longer run keying "SOS ABC10 Z" with bouncing button presses produced exactly that text.

### Vivado simulator screenshots

`morse_to_ascii_tb`: button presses for S O S, top-level signals:

![sim_morse_to_ascii_wave.png](images/sim_morse_to_ascii_wave.png)

Vivado Tcl console: the characters read out of the FIFO:

![sim_console.png](images/sim_console.png)

## Synthesis warnings

Every design was synthesized in Vivado 2020.2 for the `xc7a100tcsg324-1`, and every testbench was also run in the Vivado simulator (xsim). xsim printed the same output shown above.

| Top module | Errors | Critical warnings | Warnings |
|---|---|---|---|
| `morse_to_ascii` | 0 | 0 | 0 |

No warnings came up, so nothing had to be resolved.
