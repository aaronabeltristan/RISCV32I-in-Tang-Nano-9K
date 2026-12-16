# Datapath

**Folder:** `rtl/datapath/` | **Status:** Done

![datapath](../svg/datapath_diagram.svg)

| Module | Type | Role |
|---|---|---|
| `program_counter` | 32 FF | Current PC |
| `pc_adder` | combinational | 32-bit adder (PC + 4, PC + imm) |
| `jalr_mask` | wires | Clears bit 0 of the JALR target |
| `mux2` | combinational | 2-input mux, `WIDTH` parameter |
| `mux3` | combinational | 3-input mux, `WIDTH` parameter |
| `imm_generator` | combinational | 32-bit immediate |
| `regfile` | 32 x 32 RAM | x0-x31 |
| `alu` | combinational | Arithmetic, logic, shifts, compares |

## program_counter

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk`, `rst` | in | 1 | Clock, synchronous reset (active high) |
| `pc_next` | in | 32 | From the PC mux |
| `pc_curr` | out | 32 | Current PC |

Rising edge: `rst` -> 0 (reset vector), else `pc_next`. No alignment check.

## pc_adder

`out = A + B` (32 bits, carry discarded). Two instances: `u_pc_plus4` (B = 4) and `u_pc_plusimm` (B = imm32).

## jalr_mask

`target = {addr[31:1], 1'b0}`. The RISC-V spec requires bit 0 of the JALR target to be cleared. No hardware: wires and one constant. A separate module so the RTL viewer shows one block instead of 31 per-bit buffers.

## mux2 / mux3

| Module | Select | Output |
|---|---|---|
| `mux2` | 0 / 1 | d0 / d1 |
| `mux3` | 00 / 01 / 10 / 11 | d0 / d1 / d2 / `'x` (never selected) |

Instances in the core: `u_pc_mux`, `u_src_a_mux`, `u_result_mux` (mux3), `u_src_b_mux` (mux2). The `'x` default let synthesis save 16 LUTs.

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
| `reg_write` | in | 1 | Write enable |
| `rs1`, `rs2`, `rd` | in | 5 | Read and write addresses |
| `wdata` | in | 32 | Write data |
| `rdata1`, `rdata2` | out | 32 | Asynchronous reads |

- Write on the rising edge when `reg_write = 1` and `rd != 0`.
- Reads return 0 for x0.
- Synthesis: two copies, one per read port, in **2 BSRAM**. The read addresses come from the instruction register, so Gowin moves that register into the block RAM's address register; the behaviour stays the same as an asynchronous read. No reset loop.

## alu

| alu_op | Operation | Instructions |
|---|---|---|
| 0000 | A + B | ADD, ADDI, loads, stores, JALR, LUI, AUIPC |
| 0001 | A - B | SUB, BEQ, BNE |
| 0010 | A & B | AND, ANDI |
| 0011 | A \| B | OR, ORI |
| 0100 | A ^ B | XOR, XORI |
| 0101 | signed A < B | SLT, SLTI, BLT, BGE |
| 0110 | unsigned A < B | SLTU, SLTIU, BLTU, BGEU |
| 0111 | A << B[4:0] | SLL, SLLI |
| 1000 | A >> B[4:0] (zero fill) | SRL, SRLI |
| 1001 | A >>> B[4:0] (sign fill) | SRA, SRAI |

`zero = (out == 0)` goes to branch_logic. RISC-V has no carry, overflow or negative flags. Largest single block: 325 LUT + 32 ALU cells (the barrel shifter dominates).
