# SoC

**Folder:** `rtl/soc/` · **Module:** `rv32i_soc` · **Status:** ✅ core, memories, bus and peripherals connected

![RV32I SoC](rv32i_soc_diagram.svg)

## Contents

| Instance | Module | Role |
|---|---|---|
| `u_rst_sync` | `rst_synchronizer` | Asynchronous active-low button → synchronous active-high `rst` |
| `u_core` | `rv32i_core` | The CPU; bus master |
| `u_imem` | `instruction_memory` | 4 KB program memory (block RAM) |
| `u_bus` | `bus_interconnect` | Decode, gating, read mux ([bus.md](bus.md)) |
| `u_dmem` | `data_memory` | 1 KB RAM, slave at `0x0000_0000` |
| `u_gpio` | `gpio` | Slave at `0x8000_0000` |
| `u_uart` | `uart` | Slave at `0x8000_0100` |
| `u_timer` | `timer` | Slave at `0x8000_0200` |

The GPIO tri-state pin buffers are not in the SoC: they are in the board top ([board.md](board.md)).

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `IMEM_FILE` | `"../../program/program3.hex"` | Program for instruction memory. Relative paths resolve from the Gowin project folder `fpga/rv32i` in synthesis; testbenches override it with a path relative to the project root |
| `DMEM_WORDS` | 256 | RAM size in 32-bit words |
| `CLK_FREQ` | 12_000_000 | System clock in Hz, passed to the UART baud table |

## Ports

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | System clock (12 MHz from the PLL on the board) |
| `rst_n` | in | 1 | Reset, active low, asynchronous (button AND PLL lock on the board) |
| `pc_current` | out | 32 | Current PC (debug; unconnected in the board top) |
| `instruction` | out | 32 | Current instruction (debug; unconnected in the board top) |
| `gpio_out` | out | 32 | GPIO OUT register |
| `gpio_oe` | out | 32 | GPIO DIR register |
| `gpio_in` | in | 32 | GPIO pin levels |
| `uart_tx` | out | 1 | UART serial out |
| `uart_rx` | in | 1 | UART serial in |

## rst_synchronizer

| Item | Detail |
|---|---|
| Input | `rst_n`: active low, asynchronous |
| Output | `rst_sync`: synchronous, active high |
| Structure | 2 flip-flops: `rst_ff <= {rst_ff[0], ~rst_n}` |
| Initial value | `2'b11`: the system is in reset for the first two clocks after configuration, in hardware and in simulation |
| Timing | Reset asserts and releases 2 clock edges after the input changes |

## Wiring rules

| Signal | Connection |
|---|---|
| `instruction_addr` | From the core to the instruction memory address (next PC; rising-edge fetch) |
| `dmem_addr`, `dmem_wdata` | From the core to every slave directly |
| `dmem_byte_en`, `dmem_read` | Through bus_interconnect; each slave sees only its gated `byte_en` and `re` |
| `dmem_rdata` | From bus_read_mux |
| Peripheral `rst` | `rst_sync`; the data memory has no reset |

## Resources (synthesis, top = rv32i_soc, before the board top; falling-edge fetch, program3)

| Block | FF | LUT | ALU | Other |
|---|---|---|---|---|
| rv32i_core | 32 | 1,348 | 64 | 16 RAM16 + 1 BSRAM (register file) |
| instruction_memory | 31 | 38 | — | 1 BSRAM |
| data_memory | — | 256 | — | 128 RAM16 |
| gpio | 128 | 22 | — | — |
| uart | 75 | 121 | — | — |
| timer | 130 | 92 | 94 | — |
| rst_synchronizer | 2 | 1 | — | — |
| **Total** | **398** | **~1,910** | **158** | 144 RAM16, 2 BSRAM |

Synthesis merges small modules (controller, branch_logic, load_unit, the bus read mux) into their parents, so they appear inside other blocks' numbers. Current build with the board top and program5: 3,085 logic (36%), 348 FF, 128 RAM16, 2 BSRAM ([README](README.md)). Fmax after place & route: 17.40 MHz at 12 MHz (rising-edge fetch; the falling-edge version reached only 8.74 MHz).

## Verification

`sim/rv32i_soc_tb.sv` runs programs through the whole SoC ([verification.md](verification.md)):

| TEST | Program | Covers |
|---|---|---|
| 2 | `program2.hex` | RAM loads and stores of every size through the bus |
| 3 | `program3.hex` | Control flow through the SoC |
| 4 | `program4.hex` | GPIO, timer, UART TX and RX, unmapped block, all through the CPU |
