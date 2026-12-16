# SoC

**Folder:** `rtl/soc/` | **Module:** `rv32i_soc` | **Status:** Done: core, memories, bus and peripherals connected

![RV32I SoC](../svg/rv32i_soc_diagram.svg)

## Contents

| Instance | Module | Role |
|---|---|---|
| `u_rst_sync` | `rst_synchronizer` | Asynchronous active-low button -> synchronous active-high `rst` |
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

## Resources (synthesis, top = tang_nano_9k_top, rising-edge fetch, program5)

From Gowin's hierarchy view after synthesis:

| Block | FF | LUT | ALU | BSRAM | SSRAM (RAM16) |
|---|---|---|---|---|---|
| rv32i_core | 32 | 1,288 | 64 | **2** (register file) | - |
| instruction_memory | 31 | 372 | - | - | - |
| data_memory | - | 256 | - | - | 128 |
| bus_interconnect | - | merged into its neighbours | - | - | - |
| gpio | 78 | 18 | - | - | - |
| uart | 75 | 122 | - | - | - |
| timer | 130 | 95 | 94 | - | - |
| rst_synchronizer | 2 | 1 | - | - | - |
| gpio_tristate (board top) | - | 7 | - | - | - |
| **Total** | **348** | **2,159** | **158** | **2** | **128** |

Inside the core: ALU 316 LUT + 32 ALU cells, the PC mux about 450 LUT, the result mux 288 LUT, the B mux 66, the A mux 41, the immediate generator 37, the PC register 32 FF, the two adders 32 ALU cells.

**How Gowin mapped the memories (program-dependent):**
- **Instruction memory -> LUT ROM**, not block RAM. Program5 has 97 words, so Gowin builds the ROM from LUTs (372) plus a 31-bit output register. A larger program would move it back into block RAM.
- **Register file -> 2 BSRAM** (one copy per read port). The register file reads asynchronously in the RTL, but its read addresses (`instruction[19:15]`, `[24:20]`) come straight from the instruction register. Gowin moves that register into the block RAM's address register, which gives the same behaviour as an asynchronous read. This only works because the address comes from a register.
- **Data memory -> shadow SRAM** (128 RAM16, asynchronous). Its address is the ALU result, computed inside the cycle, so the same trick is impossible; block RAM would need an extra cycle per load.
- GPIO uses 78 FF instead of 128: with program5 Gowin removes register bits it can prove stay constant. Another program can change this.

Synthesis merges small modules (controller, branch_logic, load_unit, the bus decoder, gates and read mux) into their parents, so they appear inside other blocks' numbers. Total with the board top: 3,085 logic (36%). Fmax after place & route: 17.40 MHz at 12 MHz (rising-edge fetch; the falling-edge version reached only 8.74 MHz).

## Verification

`sim/rv32i_soc_tb.sv` runs programs through the whole SoC ([verification.md](verification.md)):

| TEST | Program | Covers |
|---|---|---|
| 2 | `program2.hex` | RAM loads and stores of every size through the bus |
| 3 | `program3.hex` | Control flow through the SoC |
| 4 | `program4.hex` | GPIO, timer, UART TX and RX, unmapped block, all through the CPU |
