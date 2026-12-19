# SoC

**Folder:** `rtl/soc/` | **Module:** `rv32i_soc` | **Status:** Done: core, memories, bus and peripherals connected

![RV32I SoC](../svg/rv32i_soc_diagram.svg)

## Contents

| Instance | Module | Role |
|---|---|---|
| `u_rst_sync` | `rst_synchronizer` | Asynchronous active-low button -> synchronous active-high `rst` |
| `u_core` | `rv32i_core` | The CPU (4-stage pipeline); bus master |
| `u_imem` | `instruction_memory` | 4 KB program memory (block RAM) |
| `u_bus` | `bus_interconnect` | Decode in EX, registered I/O request, gating, read mux in MEM ([bus.md](bus.md)) |
| `u_dmem` | `data_memory` | 1 KB RAM, slave at `0x0000_0000` |
| `u_gpio` | `gpio` | Slave at `0x8000_0000` |
| `u_uart` | `uart` | Slave at `0x8000_0100` |
| `u_timer` | `timer` | Slave at `0x8000_0200` |

The GPIO tri-state pin buffers are not in the SoC: they are in the board top ([board.md](board.md)).

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `IMEM_FILE` | `"../../program/program7.hex"` (the board top passes program5) | Program for instruction memory. Relative paths resolve from the Gowin project folder `fpga/rv32i` in synthesis; testbenches override it with a path relative to the project root |
| `DMEM_WORDS` | 256 | RAM size in 32-bit words |
| `CLK_FREQ` | 12_000_000 | System clock in Hz, passed to the UART baud table (the board top passes 50_142_857) |

## Ports

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | System clock (50.14 MHz from the PLL on the board) |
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
| `instruction_addr` | From the core to the instruction memory address (next PC, current PC during a stall; rising-edge fetch) |
| `dmem_addr`, `dmem_wdata` | From the core (EX) to the data memory directly and into bus_interconnect |
| `io_addr`, `io_wdata` | Registered copies from bus_interconnect to GPIO, UART and timer (MEM) |
| `dmem_byte_en`, `dmem_read` | Through bus_interconnect; each slave sees only its gated `byte_en` and `re` (RAM in EX, I/O registered for MEM) |
| `dmem_rdata` | From bus_read_mux, one cycle after the request (MEM) |
| Peripheral `rst` | `rst_sync`; the data memory has no reset |

## Resources (synthesis, top = tang_nano_9k_top, program5, v2 checkpoint)

From Gowin's hierarchy view after synthesis (FF / ALU cells / LUT / block RAM / RAM16):

| Block | FF | ALU | LUT | BSRAM | RAM16 |
|---|---|---|---|---|---|
| IF: PC register, PC mux | 32 | - | 120 | - | - |
| pr_if_id | 64 | - | 4 | - | - |
| control_unit (controller, alu_decoder, alu_ctrl) | - | - | 28 | - | - |
| imm_generator | - | - | 38 | - | - |
| regfile | - | - | 3 | - | 32 |
| Forwarding + operand select (ID) | - | - | 643 | - | - |
| pr_id_ex | 217 | - | 4 | - | - |
| alu | - | 64 | 459 | - | - |
| branch_comparator, PC + imm, PC + 4, address adder | - | 157 | 1 | - | - |
| store_unit | - | - | 33 | - | - |
| pr_ex_mem | 75 | - | - | - | - |
| result mux (MEM) | - | - | 159 | - | - |
| hazard_unit | - | 20 | - | - | - |
| instruction_memory | - | - | 4 | 1 | - |
| bus_interconnect | 43 | - | 8 | - | - |
| data_memory | - | - | - | 4 | - |
| gpio | 78 | - | 10 | - | - |
| uart | 75 | - | 126 | - | - |
| timer | 130 | 94 | 98 | - | - |
| rst_synchronizer, gpio_tristate | 2 | - | 8 | - | - |
| **Total** | **716** | **335** | **1,746** | **5** | **32** |

Total with the board top: 2,273 logic (26%), 716 FF (11%), 5 BSRAM (19%) for the v2.0 checkpoint build above. v2.1 (13-bit UART): 2,283 logic (27%), 718 registers, 5 BSRAM. Fmax after place & route: 52.76 MHz against the 50.14 MHz clock (over-constrained to 100 MHz; see [board.md](board.md)).

**How Gowin mapped the memories:**
- **Instruction memory -> 1 BSRAM** (synchronous read on the rising edge).
- **Data memory -> 4 BSRAM**, one per byte lane, synchronous read: the address comes from EX and the word is used in MEM.
- **Register file -> 32 RAM16** (distributed RAM, asynchronous read), forced with `syn_ramstyle`. Without the attribute Gowin used block RAM and folded part of pr_id_ex into it ([datapath.md](datapath.md#regfile)).

The forwarding and operand-select muxes are the largest single item: four 32-bit chains with three to four inputs each. Synthesis merges small modules (bus decoder and gates, branch_logic, load_unit, jalr_mask) into their neighbours, so they appear inside other blocks' numbers. v1 numbers for comparison: [CHANGELOG.md](../../CHANGELOG.md).

## Verification

`sim/rv32i_soc_tb.sv` runs programs through the whole SoC ([verification.md](verification.md)):

| TEST | Program | Covers |
|---|---|---|
| 2 | `program2.hex` | RAM loads and stores of every size through the bus (request in EX, answer in MEM) |
| 3 | `program3.hex` | Control flow through the SoC |
| 4 | `program4.hex` | GPIO, timer, UART TX and RX, unmapped block, all through the CPU and the registered I/O request |
