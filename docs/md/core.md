# Core

**Folder:** `rtl/core/` | **Module:** `rv32i_core` | **Status:** Done

![rv32i_core](../svg/rv32i_core_block_diagram.svg)

The processor itself: control unit and datapath, but no memories. The instruction port connects to the instruction memory; the data port is the bus master of `bus_interconnect`, which leads to the RAM and the peripherals ([bus.md](bus.md)).

## Ports

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `rst` | in | 1 | Synchronous reset, active high |
| `instruction` | in | 32 | Instruction at `pc_current` |
| `pc_current` | out | 32 | Current PC (debug) |
| `instruction_addr` | out | 32 | Next PC: instruction memory address (0 during reset) |
| `dmem_addr` | out | 32 | Data memory byte address (ALU result) |
| `dmem_wdata` | out | 32 | Store data, placed in its byte lanes |
| `dmem_byte_en` | out | 4 | Byte-lane write enables; 0000 = no store |
| `dmem_read` | out | 1 | Read strobe: 1 during a load (0 during reset) |
| `dmem_rdata` | in | 32 | Read word from the bus (same cycle) |

## Implemented in the core

| Item | Implementation |
|---|---|
| Register fields | `rs1 = instruction[19:15]`, `rs2 = [24:20]`, `rd = [11:7]` |
| Control | `u_control_unit` |
| PC | `u_pc` (program_counter) |
| PC + 4 | `u_pc_plus4` (pc_adder, B = 4) |
| PC + imm | `u_pc_plusimm` (pc_adder, B = imm32): branch and JAL target |
| JALR target | `u_jalr_mask`: ALU result with bit 0 cleared |
| PC mux | `u_pc_mux` (mux3): PC + 4 / PC + imm / JALR target, select `pc_src` |
| Fetch address | `instruction_addr = rst ? 0 : pc_mux_out`: the memory reads the next PC on the same edge that loads the PC |
| Immediate | `u_imm_gen` |
| Register file | `u_regfile`, write enable `reg_write & ~rst` |
| ALU A mux | `u_src_a_mux` (mux3): 0 / rdata1 / PC, select `a_sel` |
| ALU B mux | `u_src_b_mux` (mux2): rdata2 / imm, select `alu_src` |
| ALU | `u_alu` |
| Load/store | `u_lsu`, `mem_write & ~rst`, `funct3 = instruction[14:12]`, address = ALU result, store data = rdata2 |
| Read strobe | `dmem_read = mem_read & ~rst` (from the control unit, not through the LSU: a read needs no lane handling) |
| Result mux | `u_result_mux` (mux3): ALU / load data / PC + 4, select `result_src` |

## Datapath per instruction class

| Class | A | B | ALU | Result | Next PC |
|---|---|---|---|---|---|
| R-type | rdata1 | rdata2 | funct3/funct7 | ALU | PC + 4 |
| I-type ALU | rdata1 | imm (I) | funct3/funct7 | ALU | PC + 4 |
| Load | rdata1 | imm (I) | ADD | load data | PC + 4 |
| Store | rdata1 | imm (S) | ADD | - | PC + 4 |
| Branch | rdata1 | rdata2 | SUB / SLT / SLTU | - | taken ? PC + imm (B) : PC + 4 |
| JAL | - | - | - | PC + 4 | PC + imm (J) |
| JALR | rdata1 | imm (I) | ADD | PC + 4 | (rs1 + imm) & ~1 |
| LUI | 0 | imm (U) | ADD | ALU | PC + 4 |
| AUIPC | PC | imm (U) | ADD | ALU | PC + 4 |
| FENCE, ECALL, EBREAK | - | - | - | - | PC + 4 (no effect) |

## Design notes

- **Separate PC + imm adder:** during a branch the ALU compares rs1 and rs2, so the target needs its own adder.
- **Reset gating:** the instruction at address 0 is decoded during reset; `& ~rst` stops it from writing or reading.
- **Why a read strobe:** `dmem_addr` is the ALU result in every cycle, so a peripheral cannot tell a load from an instruction whose result happens to equal its address. `dmem_read` marks real loads; the UART uses it to clear RX_VALID only on a real read of DATA.
- **No combinational loop:** `alu_op` depends only on the instruction; `pc_src` depends on the ALU's `zero` flag afterwards.
- **Rising-edge fetch:** the instruction memory reads the next PC on the edge that loads the PC, so the instruction is ready right after the edge and every path has the full period. The reset mux makes word 0 ready when reset ends. (The first version fetched on the falling edge and failed 12 MHz after place & route; see [README](../../README.md#design-history-instruction-fetch).)
- **Critical paths:** a load (instruction -> register file -> ALU -> data bus -> result mux -> register file) and a taken branch (instruction -> register file -> ALU compare -> branch logic -> PC mux -> instruction memory address).
