# Datapath

**Folder:** `rtl/datapath/` | **Status:** Done

![datapath detail](../svg/datapath_diagram.svg)

The diagram shows the parts the core diagram draws as single blocks: the forwarding and operand-select muxes in ID, the inside of the ALU, the address adder and the branch comparator.

| Module | Type | Role | Stage |
|---|---|---|---|
| `program_counter` | 32 FF | PC of the instruction in IF; holds on a stall | IF |
| `pc_adder` | combinational | 32-bit adder (carry chain): PC + 4, PC + imm, rs1 + imm | IF, EX |
| `mux2` / `mux3` | combinational | 2- / 3-input mux, `WIDTH` parameter | all |
| `pr_if_id`, `pr_id_ex`, `pr_ex_mem` | FF | Pipeline registers | between stages |
| `imm_generator` | combinational | 32-bit immediate | ID |
| `regfile` | 32 x 32 distributed RAM | x0-x31 | read ID, write MEM |
| `alu` | combinational | Arithmetic, logic, shifts, compares | EX |
| `branch_comparator` | combinational | rs1 vs rs2: eq, lt, ltu | EX |
| `jalr_mask` | wires | Clears bit 0 of the JALR target | EX |

## program_counter

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk`, `rst` | in | 1 | Clock, synchronous reset (active high) |
| `stall` | in | 1 | 1 = hold the PC (load-use stall) |
| `pc_next` | in | 32 | From the PC mux |
| `pc_curr` | out | 32 | Current PC |

Rising edge: `rst` -> 0 (reset vector), else if not `stall` -> `pc_next`. No alignment check.

## pc_adder

`out = A + B` (32 bits, carry discarded), on the carry chain.

| Instance | Stage | Computes | Used for |
|---|---|---|---|
| `u_if_pc_plus4` | IF | PC + 4 | Next sequential PC |
| `u_ex_pc_plusimm` | EX | ex_pc + imm | Branch and JAL target |
| `u_ex_pc_plus4` | EX | ex_pc + 4 | JAL / JALR link value (to MEM) |
| `u_ex_addr_adder` | EX | rs1 + imm | Load / store address, JALR target, store byte offset |

## Pipeline registers

All three: synchronous; `rst` or `pipeline_flush` loads a bubble (instruction NOP = `addi x0, x0, 0`, data 0, every control 0), else if not `pipeline_stall` they load. Reset and flush win over stall.

| Register | Carries | Flush from | Stall from |
|---|---|---|---|
| `pr_if_id` | instruction, PC | redirect | load-use |
| `pr_id_ex` | instruction, PC, forwarded rs1 / rs2, imm, ALU operands A / B, `reg_write`, `alu_ctl`, `mem_write`, `mem_read`, `result_src`, `branch`, `jal`, `jalr` | redirect or load-use | tied 0 |
| `pr_ex_mem` | instruction, ALU result, PC + 4, `reg_write`, `result_src` | tied 0 | tied 0 |

The data memory request (address, store data, strobes) is not in `pr_ex_mem`: it leaves directly from EX and is captured by the memory and the bus at the same edge.

## Forwarding and operand select

Four mux chains in ID (`mux2` x9, `mux3` x1). Each chain adds the late sources last, so `ex_alu_res` (the latest signal) passes a single 2:1 mux:

| Chain | Early (register file, PC, imm, 0) | Then | Last | Output |
|---|---|---|---|---|
| ALU A | `u_id_alu_a_pre` (mux3: 0 / rs1 / PC by `a_sel`) | `u_id_alu_a_mem` | `u_id_alu_a_ex` | `id_alu_a` |
| ALU B | `u_id_alu_b_pre` (rs2 / imm by `alu_src`) | `u_id_alu_b_mem` | `u_id_alu_b_ex` | `id_alu_b` |
| rs1 | register file | `u_id_fwd1_mem` | `u_id_fwd1_ex` | `id_rdata1` |
| rs2 | register file | `u_id_fwd2_mem` | `u_id_fwd2_ex` | `id_rdata2` |

Selects: `id_fwd_a` / `id_fwd_b` from hazard_unit (10 = MEM, 01 = EX); for A and B they are ANDed with `a_sel = rs1` / `alu_src = rs2`, so a forwarded value never replaces PC, 0 or an immediate.

## mux2 / mux3

| Module | Select | Output |
|---|---|---|
| `mux2` | 0 / 1 | d0 / d1 |
| `mux3` | 00 / 01 / 10 / 11 | d0 / d1 / d2 / `'x` (never selected) |

## imm_generator

| imm_src | Format | Immediate | Range | Used by |
|---|---|---|---|---|
| 000 | I | `{{20{i[31]}}, i[31:20]}` | -2048 ... 2047 | ALU immediates, loads, JALR |
| 001 | S | `{{20{i[31]}}, i[31:25], i[11:7]}` | -2048 ... 2047 | Stores |
| 010 | B | `{{20{i[31]}}, i[7], i[30:25], i[11:8], 0}` | -4096 ... 4094 | Branches |
| 011 | J | `{{12{i[31]}}, i[19:12], i[20], i[30:21], 0}` | +/-1 MiB | JAL |
| 100 | U | `{i[31:12], 12'd0}` | upper 20 bits | LUI, AUIPC |

The sign bit is always `instr[31]`; B and J targets are even, so bit 0 is implied.

## regfile

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `reg_write` | in | 1 | Write enable (from MEM) |
| `rs1`, `rs2` | in | 5 | Read addresses (ID) |
| `rd` | in | 5 | Write address (from MEM) |
| `wdata` | in | 32 | Write data (MEM result) |
| `rdata1`, `rdata2` | out | 32 | Asynchronous reads |

- Write on the rising edge when `reg_write = 1` and `rd != 0`; reads return 0 for x0.
- Reading the register MEM writes in the same cycle returns the old value; the core forwards the MEM result in that case.
- **`syn_ramstyle = "distributed_ram"`:** 32 RAM16 (two copies, one per read port). Without it GowinSynthesis built the register file from block RAM (synchronous read) and folded part of `pr_id_ex` into it, without a warning. That is a change RTL simulation cannot check, it put an extra LUT level and a long route in EX, and it cost 14% Fmax. No reset loop.

## alu

| Port | Dir | Width | Description |
|---|---|---|---|
| `A`, `B` | in | 32 | Operands, straight from `pr_id_ex` |
| `alu_ctl` | in | 10 | Decoded control from alu_ctrl ([control_unit.md](control_unit.md)) |
| `out` | out | 32 | Result |
| `zero` | out | 1 | `out == 0` (unused) |

All groups are computed in parallel; `alu_ctl[4:0]` (one-hot) picks one with an AND-OR:

| Group | alu_ctl | Computes | Instructions |
|---|---|---|---|
| arith | [0], SUB = [5] | `A + (B ^ {32{SUB}}) + SUB`: add and sub on one carry chain | ADD, ADDI, SUB, loads, stores, JALR, LUI, AUIPC |
| logic | [1], op = [7:6] | 00 `A & B`, 01 `A \| B`, 10 `A ^ B`: one LUT per bit | AND(I), OR(I), XOR(I) |
| cmp | [2], UNSIGNED = [8] | 33-bit `A - B`: borrow = unsigned less-than; signed: if the signs differ the negative one is smaller | SLT(I), SLTU(I) |
| sll | [3] | `A << B[4:0]` | SLL, SLLI |
| sr | [4], SRA = [9] | one 33-bit arithmetic shifter, fill bit `SRA & A[31]` | SRL(I), SRA(I) |

An unused `alu_op` selects no group (result 0). RISC-V has no carry, overflow or negative flags. Synthesis: 459 LUT + 64 ALU cells.

## branch_comparator

| Port | Dir | Width | Description |
|---|---|---|---|
| `a`, `b` | in | 32 | rs1, rs2 (forwarded values from `pr_id_ex`) |
| `eq` | out | 1 | a == b |
| `lt` | out | 1 | a < b, signed |
| `ltu` | out | 1 | a < b, unsigned |

One 33-bit subtraction gives both less-than flags (same rule as the ALU compare). Synthesis: 64 ALU cells; on its own it reaches 123 MHz.

## jalr_mask

`target = {addr[31:1], 1'b0}` on the address-adder output. The RISC-V spec requires bit 0 of the JALR target to be cleared. No hardware: wires and one constant.
