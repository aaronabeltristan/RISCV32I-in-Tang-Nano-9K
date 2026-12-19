# Core

**Folders:** `rtl/core/`, `rtl/hazard/` | **Modules:** `rv32i_core`, `hazard_unit` | **Status:** Done: 4-stage pipeline (RTL simulation; not yet on the board)

![rv32i_core overview](../svg/rv32i_core_block_diagram.svg)

The processor itself: control, datapath and hazard unit, but no memories. The instruction port connects to the instruction memory; the data port is the bus master of `bus_interconnect`, which leads to the RAM and the peripherals ([bus.md](bus.md)). Every signal is shown in the detailed diagram:

![rv32i_core detail](../svg/rv32i_core_pipeline_diagram.svg)

## Ports

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `rst` | in | 1 | Synchronous reset, active high (PC -> 0, pipeline registers -> bubbles) |
| `if_instruction` | in | 32 | Instruction at `pc_current` (IF) |
| `pc_current` | out | 32 | PC of the instruction in IF (debug) |
| `instruction_addr` | out | 32 | Fetch address: next PC; the current PC during a load-use stall; 0 during reset |
| `dmem_addr` | out | 32 | Data byte address, rs1 + imm from the address adder (EX) |
| `dmem_wdata` | out | 32 | Store data, placed in its byte lanes (EX) |
| `dmem_byte_en` | out | 4 | Byte-lane write enables; 0000 = no store (EX) |
| `dmem_read` | out | 1 | Read strobe: 1 for a load in EX (0 during reset) |
| `dmem_rdata` | in | 32 | Read word, one cycle after the request (used in MEM) |

## Stages

| Stage | Instances | Work |
|---|---|---|
| IF | `u_pc`, `u_if_pc_plus4`, `u_pc_mux`, `u_fetch_addr_mux` | PC register (holds on a stall), PC + 4, PC mux (PC + 4 / branch or JAL target / JALR target, select `pc_src` from EX), fetch address (current PC during a stall) |
| pr_if_id | `u_pr_if_id` | Instruction and PC |
| ID | `u_control`, `u_imm_gen`, `u_regfile`, forwarding and operand-select muxes | Decode once; immediate; register read; rs1 / rs2 forwarded from EX or MEM; ALU operands A (0 / rs1 / PC) and B (rs2 / imm) |
| pr_id_ex | `u_pr_id_ex` | Instruction, PC, forwarded rs1 / rs2, imm, ALU operands A / B, every control |
| EX | `u_alu`, `u_ex_addr_adder`, `u_jalr_mask`, `u_branch_comparator`, `u_branch_logic`, `u_ex_pc_plusimm`, `u_ex_pc_plus4`, `u_store_unit` | ALU; data address rs1 + imm; JALR target; branch decision -> `pc_src`; branch / JAL target; link value; store lanes. The data request leaves here |
| pr_ex_mem | `u_pr_ex_mem` | Instruction, ALU result, PC + 4, `reg_write`, `result_src` |
| MEM | `u_load_unit`, `u_result_mux`, register write | Load lane select and extension on the word from the bus; result mux (ALU / load / PC + 4); write rd |
| all | `u_hazard_unit` | Forwarding selects, load-use stall, flushes |

The 32-bit instruction travels through all three pipeline registers: EX and MEM take `rd` (`[11:7]`) and `funct3` (`[14:12]`) from their own copy.

## Hazard unit

| Hazard | Detection | Action |
|---|---|---|
| Data (ALU result) | ID reads a register that EX or MEM writes | Forward: EX result wins over MEM result over the register file. x0 is never forwarded |
| Load-use | Load in EX, its `rd` (not x0) equals rs1 or rs2 of the instruction in ID | Stall 1 cycle: PC and pr_if_id hold, bubble into pr_id_ex. Next cycle the value comes from MEM |
| Control | `pc_src != 00` in EX (taken branch, JAL, JALR) | Flush pr_if_id and pr_id_ex: 2-cycle penalty |

`hazard_unit` works on register numbers and controls only (no data), so its outputs are ready early in the cycle.

| Port | Dir | Width | Description |
|---|---|---|---|
| `id_rs1`, `id_rs2` | in | 5 | Registers read in ID |
| `ex_rd`, `ex_reg_write`, `ex_mem_read` | in | 5, 1, 1 | Register written in EX; EX writes it; EX is a load |
| `ex_pc_src` | in | 2 | Redirect from branch_logic |
| `mem_rd`, `mem_reg_write` | in | 5, 1 | Register written in MEM |
| `id_fwd_a`, `id_fwd_b` | out | 2 | 00 register file, 01 EX result, 10 MEM result |
| `stall_pc`, `stall_if_id` | out | 1 | Load-use hold |
| `flush_if_id`, `flush_id_ex` | out | 1 | Redirect (both); load-use (pr_id_ex only) |
| `stall_id_ex`, `stall_ex_mem`, `flush_ex_mem` | out | 1 | Tied 0 (ports for later: traps, bus wait) |

## Forwarding and operand select (ID)

The ALU operands are chosen in ID, so the ALU in EX starts straight from `pr_id_ex`. The sources arrive at different times: the register file, PC, immediate and the selects early; `mem_result` late (after the load unit); `ex_alu_res` last (after the whole ALU). The muxes are ordered so the latest source passes one 2:1 mux:

```
A:   (0 / rs1 / PC by a_sel)  -> MEM result if a_sel = rs1 and id_fwd_a = 10 -> EX result if a_sel = rs1 and id_fwd_a = 01
B:   (rs2 / imm by alu_src)   -> MEM result if alu_src = rs2 and id_fwd_b = 10 -> EX result if alu_src = rs2 and id_fwd_b = 01
rs1: register file            -> MEM result if id_fwd_a = 10 -> EX result if id_fwd_a = 01      (address adder, comparator)
rs2: register file            -> MEM result if id_fwd_b = 10 -> EX result if id_fwd_b = 01      (comparator, store data)
```

Masking with `a_sel` / `alu_src` matters: LUI, AUIPC and immediates have bits in the rs1 / rs2 fields that can look like a register just written; the operand must stay 0, PC or the immediate.

**EX forwards the ALU result only.** A load in EX stalls instead, and when JAL / JALR is in EX the instruction in ID is always flushed, so its link value (PC + 4) only reaches later instructions from MEM or the register file. If branches were ever resolved earlier or predicted, PC + 4 would need forwarding from EX again.

## Datapath per instruction class

| Class | A (ID) | B (ID) | ALU (EX) | Address adder (EX) | Result (MEM) | Next PC (EX) |
|---|---|---|---|---|---|---|
| R-type | rs1 | rs2 | funct3/funct7 | - | ALU | PC + 4 |
| I-type ALU | rs1 | imm (I) | funct3/funct7 | - | ALU | PC + 4 |
| Load | rs1 | imm (I) | ADD (byte offset for MEM) | rs1 + imm -> dmem_addr | load data | PC + 4 |
| Store | rs1 | imm (S) | ADD | rs1 + imm -> dmem_addr, byte offset | - | PC + 4 |
| Branch | rs1 | rs2 | (unused) | - | - | comparator: taken ? PC + imm (B) : PC + 4 |
| JAL | - | - | - | - | PC + 4 | PC + imm (J) |
| JALR | rs1 | imm (I) | ADD | rs1 + imm -> jalr_mask | PC + 4 | (rs1 + imm) & ~1 |
| LUI | 0 | imm (U) | ADD | - | ALU | PC + 4 |
| AUIPC | PC | imm (U) | ADD | - | ALU | PC + 4 |
| FENCE, ECALL, EBREAK | - | - | - | - | - | PC + 4 (no effect) |

## Design notes

- **Decode once, in ID:** every control is decoded from the instruction in ID and carried in `pr_id_ex` / `pr_ex_mem`, so no decoder sits on the EX path.
- **Address adder:** loads, stores and JALR need only rs1 + imm, so a separate adder computes it in parallel with the ALU; the data address and the JALR target skip the ALU result mux.
- **Branch comparator:** branches compare rs1 and rs2 directly (eq, lt, ltu), in parallel with the ALU, instead of using the ALU and a zero flag.
- **Reset:** the pipeline registers reset to bubbles; `reg_write`, `mem_write` and `mem_read` are also gated with `~rst`, and the fetch address is 0 during reset so word 0 is ready when reset ends.
- **Read strobe:** `dmem_addr` changes every cycle; `dmem_read` marks real loads, so the UART clears RX_VALID only on a real read of DATA.
- **Fetch:** the instruction memory reads `instruction_addr` on the edge that loads the PC (rising-edge fetch from v1). During a load-use stall the current PC is read again, so the same instruction stays on `if_instruction`.
- **Slowest paths (45.22 MHz):** MEM load -> forwarding / write-back; EX shift -> forwarding; branch decision -> flush and fetch address. See the [README](../../README.md#synthesis-gw1nr-9-top--tang_nano_9k_top-program5).
