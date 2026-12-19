# Board: Sipeed Tang Nano 9K

**Folders:** `rtl/board/`, `constraints/` | **Module:** `tang_nano_9k_top` | **Status:** Done: place & route meets 50.14 MHz (Fmax 52.76 MHz); v1 ran on the board, the 50.14 MHz v2 build not yet tested on it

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
| `u_pll` (Gowin `rPLL`) | 27 MHz -> 50.14 MHz system clock |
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
CLKOUT = 27 MHz x (FBDIV_SEL + 1) / (IDIV_SEL + 1) = 27 x 13 / 7 = 50.142857 MHz
```

| Setting | Value | Device limit |
|---|---|---|
| IDIV_SEL | 6 (/7) | PFD = 3.857 MHz (range 3-400 MHz) |
| FBDIV_SEL | 12 (x13) | - |
| ODIV_SEL | 16 | VCO = 802 MHz (range 400-1200 MHz) |

`CLK_FREQ` in the board top must match (50_142_857); the UART baud table is computed from it.

**Why not exactly 50 MHz:** 50/27 cannot be reduced, so 50 MHz needs IDIV / 27, a PFD of 1 MHz, below the 3 MHz minimum. With IDIV at most /9 the nearest settings are 27 x 13 / 7 = 50.14 MHz and 27 x 11 / 6 = 49.5 MHz.

| Clock | IDIV_SEL | FBDIV_SEL | ODIV_SEL | Use |
|---|---|---|---|---|
| 12 MHz | 8 | 3 | 48 | v1 and v2.0 |
| 40.5 MHz | 1 | 2 | 16 | Intermediate step |
| **50.14 MHz** | **6** | **12** | **16** | **Current** |
| 49.5 MHz | 5 | 10 | 16 | Fallback, about 0.26 ns more slack |
| 45.0 MHz | 2 | 4 | 16 | Fallback with margin below every Fmax measured so far |

The PLL's other outputs (CLKOUTP 50.14 MHz, CLKOUTD 25.07 MHz, CLKOUTD3 16.71 MHz) are unused.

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
create_generated_clock -name clk_sys -source [get_ports {sys_clk}] -master_clock sys_clk -multiply_by 100 -divide_by 27 [get_pins {u_pll/CLKOUT}]
```

Without the second line, Gowin derives `u_pll/CLKOUT` from the PLL settings (50.143 MHz). The second line replaces it with **`clk_sys` at 100 MHz**, a deliberate over-constraint: Gowin warns `TA1123` (the clock does not match the PLL), and place & route works harder on the critical paths. The hardware still runs at 50.14 MHz.

**Reading the report with the over-constraint:**

| Report item | What to check |
|---|---|
| Max Frequency Summary, `clk_sys` | Actual Fmax **>= 50.143 MHz**. The red colour is against 100 MHz and can be ignored |
| Total Negative Slack, `clk_sys` Setup | Negative is expected (against 10 ns); no single path may be worse than -9.943 ns |
| Total Negative Slack, `clk_sys` Hold | Must be **0.000**: hold does not depend on the clock frequency |

| Result | Value |
|---|---|
| Fmax after place & route (v2.1, `clk_sys` 100 MHz, Place Option 2) | **52.76 MHz**: worst path about 18.96 ns of 19.94 ns, hold clean |
| Same RTL, constraint 50.14 MHz (no over-constraint) | 47.33 MHz: failed by 1.19 ns |
| Same RTL, `clk_sys` 60 MHz | 49.88 MHz: failed |
| v2.0 RTL (12-bit UART), constraint 50.14 MHz | 54.33 MHz |
| v2.0 RTL against the 12 MHz constraint | 45.22 MHz (worst path about 22.1 ns of 83.3 ns: the placer had no reason to optimise) |
| v1 single-cycle | 17.40 MHz (~57.5 ns of 83.3 ns) |
| Earlier falling-edge fetch | 8.74 MHz after place & route: failed 12 MHz (half-period path ~57 ns of 41.7 ns) |

If routing seems to hang at Routing Phase 2, turn off Project -> Configuration -> Place & Route -> Route -> **Run Timing Driven**; the timing report still checks the result.

## Programming

| Item | Value |
|---|---|
| Tool | openFPGALoader (OSS CAD Suite) through `.\load_fpga.ps1` in the project folder: SRAM by default, `-Flash` for the on-chip flash, `-Detect` to check the board. It finds openFPGALoader on PATH or in `C:\oss-cad-suite` (adding the suite's `bin` and `lib` for that run only) and warns when `rtl/` or `constraints/` files are newer than the bitstream |
| PATH | Keep `C:\oss-cad-suite\bin` off the permanent PATH: it also contains Icarus Verilog 14.0 (devel), which shadows the installed Icarus and rejects code the installed version accepts (an enum assigned through `? :` in `uart_rx`) |
| Target | SRAM (lost at power-off; reload after each power cycle). Gowin advises against writing the on-chip flash through the board's USB-JTAG |
| Gowin Programmer 1.9.11.02 | Found the cable and the device but hung at 0% during SRAM Program. A hung instance also keeps the USB-JTAG open ("Cable failed to open via the channel") until it is ended in Task Manager |
| Why it hung | The debugger's interface A (JTAG) shows as **"JTAG Debugger"** with a generic WinUSB/libusb driver, while interface B keeps the FTDI driver (USB Serial Converter B, COM6). Gowin Programmer needs the FTDI driver on interface A; openFPGALoader works with WinUSB. Putting the FTDI driver back on interface A would restore Gowin Programmer and GAO, and openFPGALoader would then likely need the driver switched again |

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
