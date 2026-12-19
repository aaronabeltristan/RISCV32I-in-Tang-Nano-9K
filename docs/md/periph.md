# Peripherals

**Folder:** `rtl/periph/` | **Status:** Done: GPIO, UART and timer verified with unit testbenches

All three use the same slave interface and the same conventions. The peripherals themselves did not change in v2: bus_interconnect registers the request from the core's EX stage, so a peripheral sees each access (write, read, read side effect) in the core's MEM stage.

| Port | Dir | Width | Meaning |
|---|---|---|---|
| `clk`, `rst` | in | 1 | Clock, synchronous active-high reset |
| `sel` | in | 1 | Peripheral selected (registered select from bus_interconnect) |
| `addr` | in | 32 | Byte address (`io_addr`, registered); only addr[4:2] (register select) is used |
| `wdata` | in | 32 | Write data (`io_wdata`, registered), already placed in its byte lanes by the store unit |
| `byte_en` | in | 4 | Gated byte-lane write enables |
| `re` | in | 1 | Gated read strobe |
| `rdata` | out | 32 | Read data (combinational on `addr`) |

| Convention | Rule |
|---|---|
| Registers | One per 32-bit word; offset = addr[4:2] x 4 (up to 8 per peripheral) |
| Byte writes | Every writable register honours `byte_en`: SB, SH and SW all work |
| Unused offsets | Read 0, writes ignored |
| Reset | Synchronous, active high, through `rst_synchronizer` |
| Write-1-to-clear (W1C) | Status flags are cleared by writing 1 to them; writing 0 leaves them |
| Set wins over clear | If a flag is set and cleared in the same clock, it stays set (no event is lost) |
| Pins | Asynchronous inputs pass through `sync_2ff` (2 flip-flops) |

**Shared modules** (`rtl/periph/common/`):

| Module | Role |
|---|---|
| `byte_reg` | 32-bit register with per-byte write enables and a reset value parameter |
| `sync_2ff` | Two-flip-flop synchroniser for pins, `WIDTH` parameter, no reset |

---

## GPIO: `0x8000_0000`

![gpio](../svg/gpio_diagram.svg)

**Files:** `rtl/periph/gpio/gpio.sv`, `rtl/periph/gpio/gpio_tristate.sv`

32-bit general-purpose I/O with a direction register: every pin can be an input or an output, chosen by software at run time.

| Offset | Name | Access | Reset | Meaning |
|---|---|---|---|---|
| `0x00` | OUT | R/W | 0 | Value driven on pins whose DIR bit is 1 |
| `0x04` | IN | R | - | Pin levels after the 2-FF synchroniser (2 clocks late); shows the real level even for output pins |
| `0x08` | DIR | R/W | 0 | 1 = output, 0 = input. **All pins are inputs after reset** |

| Port (pin side) | Dir | Width | Meaning |
|---|---|---|---|
| `gpio_out` | out | 32 | OUT register |
| `gpio_oe` | out | 32 | DIR register (output enable) |
| `gpio_in` | in | 32 | Pin levels |

**Tri-state buffers:** `gpio_tristate` (`pad = oe ? out : Z`, `in = pad`) is instantiated in the board top, on the pins. FPGAs have tri-state drivers only in their I/O buffers. The board top decides how many bits reach real pins (`GPIO_PINS`, currently 7); the other bits read 0 in IN.

**Using it:** LEDs and buttons on the Tang Nano 9K are active low. To light LED n: set DIR bit n to 1, write 0 to OUT bit n. A pressed button reads 0. Bit-banged protocols (SPI, I^2C with open-drain via DIR) are possible in software.

**Resources:** 128 FF (OUT 32, DIR 32, IN synchroniser 64), about 22 LUT.

---

## UART: `0x8000_0100`

![uart](../svg/uart_diagram.svg)

**Files:** `rtl/periph/uart/uart.sv`, `uart_tx.sv`, `uart_rx.sv`, `baud_table.sv`

8N1 (8 data bits, no parity, 1 stop bit), LSB first, full duplex.

| Offset | Name | Access | Reset | Meaning |
|---|---|---|---|---|
| `0x00` | DATA | W / R | 0 | **Write** byte 0: send it (ignored while TX_BUSY = 1). **Read**: last received byte; clears RX_VALID |
| `0x04` | STATUS | R / W1C | 0 | Bit 0 TX_BUSY, bit 1 RX_VALID, bit 2 RX_OVERRUN (a byte arrived while the previous one was unread; write 1 to bit 2 to clear) |
| `0x08` | BAUD | R/W | 4 | Bits [2:0] = baud select; change only while TX and RX are idle |

**Baud table** (computed from `CLK_FREQ` with rounding; the board clock is 50.142857 MHz):

| BAUD | Rate | Clocks per bit at 50.14 MHz | Error | At 12 MHz (v2.0) |
|---|---|---|---|---|
| 0 | 9600 | 5223 | +0.004% | 1250 |
| 1 | 19200 | 2612 | -0.015% | 625 |
| 2 | 38400 | 1306 | -0.015% | 313 |
| 3 | 57600 | 871 | -0.053% | 208 |
| 4 (reset), 6, 7 | 115200 | 435 | +0.062% | 104 |
| 5 | 230400 | 218 | -0.168% | 52 |

**Divider width:** `clks_per_bit` and the TX / RX counters are 13 bits (max 8191), enough for 9600 baud up to 78.6 MHz (14 bits would reach 157 MHz). They were 12 bits up to v2.0 (max 4095, 39.3 MHz). A value that does not fit is cut without any warning, and a counter that cannot reach `clks_per_bit - 1` never finishes a bit, so TX stays busy and RX never completes. Check the width whenever the clock changes.

| Module | Role |
|---|---|
| `uart_tx` | State machine IDLE -> START -> 8 x DATA -> STOP; `busy` while not idle |
| `uart_rx` | Samples each bit in its middle; a low pulse shorter than half a bit is rejected as a glitch; a frame whose stop bit is 0 is dropped |
| `baud_table` | baud_sel -> clocks per bit, for any `CLK_FREQ` (13 bits: up to ~78 MHz at 9600 baud) |

**Reads with a side effect:** reading DATA clears RX_VALID, using `sel & re` so only a real load counts. If a byte arrives in the same clock as the read, RX_VALID stays set (set wins).

**Pins:** `uart_tx` (idle high), `uart_rx` (through `sync_2ff`). On the Tang Nano 9K they connect to the on-board USB serial converter (pins 17 and 18).

**Resources:** 77 FF with the 13-bit counters (75 FF at 12 bits), about 121 LUT.

---

## Timer: `0x8000_0200`

![timer](../svg/timer_diagram.svg)

**Files:** `rtl/periph/timer/timer.sv`, `timer_prescaler.sv`, `timer_counter.sv`

32-bit up-counter with prescaler and compare. No pins.

| Offset | Name | Access | Reset | Meaning |
|---|---|---|---|---|
| `0x00` | CTRL | R/W | 0 | Bit 0 EN: 1 = counting |
| `0x04` | COUNT | R/W | 0 | The counter; writable per byte (a write wins over the increment in the same clock) |
| `0x08` | CMP | R/W | 0 | Compare value |
| `0x0C` | STATUS | R / W1C | 0 | Bit 0 MATCH: set when EN = 1 and COUNT = CMP; write 1 to clear |
| `0x10` | PRESCALE | R/W | 0 | COUNT increments every PRESCALE + 1 clocks |

| Module | Role |
|---|---|
| `timer_prescaler` | One-clock tick every PRESCALE + 1 clocks while enabled (">=" so lowering PRESCALE is safe) |
| `timer_counter` | The counter: increments on tick, per-byte writable |

**At 50.14 MHz:** PRESCALE 0 counts every 19.94 ns and COUNT wraps after about 85.7 s; PRESCALE 50142 gives 1 ms ticks (+3 ppm). 1 us is not a whole number of clocks: PRESCALE 49 gives 0.997 us. (At 12 MHz: 83.3 ns, 358 s, PRESCALE 11 = 1 us.)

**Interrupts:** MATCH is the planned interrupt source once traps exist; until then software polls STATUS.

**Resources:** 130 FF, about 92 LUT and 94 ALU cells (the 32-bit prescaler counter and its compare are the largest part).

---

## Verification

| Testbench | Method | Result |
|---|---|---|
| `sim/gpio_tb.sv` | Directed + 2,000 random accesses against a model; simulated external device on the pads; synchroniser delay | PASS |
| `sim/timer_tb.sv` | Cycle-accurate model compared every clock; directed (prescaler, match, W1C, set wins) + 3,000 random accesses | PASS |
| `sim/uart_tb.sv` | Independent serial sender and receiver in the testbench; TX/RX at 115200, 230400 and 9600; overrun, glitch, framing error; 20-byte loopback | PASS |
