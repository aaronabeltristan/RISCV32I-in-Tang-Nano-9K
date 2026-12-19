# Board: Sipeed Tang Nano 9K

**Folders:** `rtl/board/`, `constraints/` | **Module:** `tang_nano_9k_top` | **Status:** Done: place & route meets 12 MHz; v1 ran on the board, v2 not yet tested on it

![tang_nano_9k_top](../svg/board_diagram.svg)

## Device

| Item | Value |
|---|---|
| FPGA | Gowin GW1NR-LV9**QN88P**C6/I5 (the "P" variant has the on-chip PSRAM) |
| Resources | 8,640 LUT4, 6,693 FF (as reported by Gowin), 26 BSRAM, 17,280 bits of shadow SRAM |
| Crystal | 27 MHz on pin 52 |

## tang_nano_9k_top

The only module connected to pins.

| Instance | Role |
|---|---|
| `u_pll` (Gowin `rPLL`) | 27 MHz -> 12 MHz system clock |
| `u_gpio_pads` (`gpio_tristate`) | Tri-state buffers for the GPIO pins that exist on the board |
| `u_soc` (`rv32i_soc`) | The system; `rst_n` = button AND PLL lock |

| Parameter | Default | Description |
|---|---|---|
| `IMEM_FILE` | `"../../program/program5.hex"` | Program, relative to `fpga/rv32i` (program5: Fibonacci over UART) |
| `GPIO_PINS` | 7 | GPIO bits that reach pins; must match the `.cst` |

| Port | Dir | Width | Pin |
|---|---|---|---|
| `sys_clk` | in | 1 | 52 |
| `rst_n` | in | 1 | 4 |
| `gpio_pad` | inout | 7 | see below |
| `uart_tx` | out | 1 | 17 |
| `uart_rx` | in | 1 | 18 |

## PLL

```
CLKOUT = 27 MHz x (FBDIV_SEL + 1) / (IDIV_SEL + 1) = 27 x 4 / 9 = 12 MHz
```

| Setting | Value | Device limit |
|---|---|---|
| IDIV_SEL | 8 (/9) | PFD = 3 MHz (range 3-400 MHz: at the minimum) |
| FBDIV_SEL | 3 (x4) | - |
| ODIV_SEL | 48 | VCO = 576 MHz (range 400-1200 MHz) |

Gowin's timing analysis recognises the PLL and derives the 12 MHz clock automatically (`u_pll/CLKOUT`). The PLL's other outputs (CLKOUTP 12 MHz, CLKOUTD 6 MHz, CLKOUTD3 4 MHz) are unused.

**Reset:** the SoC is held in reset while the button is pressed or the PLL has not locked, so the first instruction runs on a stable clock.

## Pins (`constraints/tang_nano_9k.cst`)

| Port | Pin | Board part | I/O standard | Polarity |
|---|---|---|---|---|
| `sys_clk` | 52 | 27 MHz crystal | LVCMOS33 | - |
| `rst_n` | 4 | Reset button | LVCMOS18, pull-up | Active low |
| `uart_tx` | 17 | USB serial (BL702) | LVCMOS33 | Idle high |
| `uart_rx` | 18 | USB serial (BL702) | LVCMOS33 | Idle high |
| `gpio_pad[5:0]` | 10, 11, 13, 14, 15, 16 | 6 LEDs | LVCMOS18, pull-up, 8 mA | Active low: OUT = 0 lights the LED |
| `gpio_pad[6]` | 3 | User button | LVCMOS18, pull-up | Active low: IN = 0 when pressed |

The LEDs and buttons are on a 1.8 V bank. After reset, GPIO DIR = 0 releases the LED pins and the pull-ups keep the LEDs off.

**Pin 4** is also the JTAG select pin. If place & route reports a dual-purpose-pin error (PR2017), enable it as regular I/O in Project -> Configuration -> Dual-Purpose Pin.

**Adding GPIO pins:** raise `GPIO_PINS` in the board top and add `gpio_pad[n]` lines to the `.cst`. The SoC and the GPIO module need no change.

## Timing (`constraints/tang_nano_9k.sdc`)

```
create_clock -name sys_clk -period 37.037 -waveform {0 18.518} [get_ports {sys_clk}]
```

Only the 27 MHz input is declared; the PLL output clocks are derived from it.

| Result | Value |
|---|---|
| Fmax after place & route (v2, 4-stage pipeline, Place Option 2) | **45.22 MHz** against the 12 MHz constraint (worst path about 22.1 ns of 83.3 ns) |
| v1 single-cycle | 17.40 MHz (~57.5 ns of 83.3 ns) |
| Earlier falling-edge fetch | 8.74 MHz after place & route: failed 12 MHz (half-period path ~57 ns of 41.7 ns) |

If routing seems to hang at Routing Phase 2, turn off Project -> Configuration -> Place & Route -> Route -> **Run Timing Driven**; the timing report still checks the result.

## Programming

| Item | Value |
|---|---|
| Tool | openFPGALoader (OSS CAD Suite), run through the suite's environment so its libraries are found: `cmd /c "C:\oss-cad-suite\environment.bat && openFPGALoader -b tangnano9k fpga\rv32i\impl\pnr\rv32i.fs"` |
| Target | SRAM (lost at power-off; reload after each power cycle). Gowin advises against writing the on-chip flash through the board's USB-JTAG |
| Gowin Programmer 1.9.11.02 | Found the cable and the device but hung at 0% during SRAM Program. A hung instance also keeps the USB-JTAG open ("Cable failed to open via the channel") until it is ended in Task Manager |

## First hardware test (v1)

`program/program5.hex` (Fibonacci): the UART prints F(0) to F(47) at 115200 baud, one line every 250 ms, repeating; LED0 toggles on every line. **Both worked on the first load.** This exercises the core, the rising-edge fetch, RAM, the UART TX, the timer, GPIO output, the PLL clock and the reset path on real hardware.

## Gowin project

| Item | Value |
|---|---|
| Project file | `fpga/rv32i/rv32i.gprj` (not in git: `fpga/` is ignored) |
| Top module | `tang_nano_9k_top` |
| Sources | All `rtl/**/*.sv` files linked in place (not copied), plus `constraints/tang_nano_9k.cst` and `.sdc` |
| Language | SystemVerilog 2017 |
| Synthesis options | Max Fanout 1000 (default; 24 and 8 were tried and gave no gain), RAM Style Auto (the register file sets its own `syn_ramstyle`) |
| Place & Route options | Place Option 2 (best of the values tried: 37.58 -> 38.43 MHz before the last RTL change) |

`rPLL` is a Gowin primitive, so Icarus cannot simulate `tang_nano_9k_top`; `rv32i_soc_tb` tests everything below it.
