# Control unit

**Folder:** `rtl/control_unit/` | **Status:** Done for RV32I

![control_unit](../svg/control_unit_diagram.svg)

| Module | Type | Stage | Role |
|---|---|---|---|
| `control_unit` | wrapper | ID | Decodes one instruction into every control the pipeline needs |
| `controller` | combinational | ID | Opcode -> datapath controls |
| `alu_decoder` | combinational | ID | `alu_kind` + funct fields -> `alu_op` |
| `alu_ctrl` | combinational | ID | `alu_op` -> `alu_ctl` (the ALU needs no further decoding) |
| `branch_logic` | combinational | EX | `branch`/`jal`/`jalr` + comparator flags + funct3 -> `pc_src` |

Every control is decoded once, in ID, and travels to EX and MEM in the pipeline registers. `branch_logic` needs the comparator flags, which exist only in EX, so it sits outside `control_unit`.

## control_unit

| Port | Dir | Width | Description | Used in |
|---|---|---|---|---|
| `instruction` | in | 32 | Instruction in ID | ID |
| `reg_write` | out | 1 | Write rd | MEM |
| `imm_src` | out | 3 | Immediate format | ID |
| `alu_src` | out | 1 | ALU B: 0 rs2, 1 imm | ID (operand select) |
| `a_sel` | out | 2 | ALU A: 00 zero, 01 rs1, 10 PC | ID (operand select) |
| `alu_ctl` | out | 10 | Decoded ALU control | EX |
| `mem_write` | out | 1 | Store | EX |
| `mem_read` | out | 1 | Load (bus read strobe; load-use detection) | EX |
| `result_src` | out | 2 | 00 ALU, 01 load, 10 PC + 4 | MEM |
| `branch`, `jal`, `jalr` | out | 1 | To branch_logic | EX |

Fields used: `opcode = [6:0]`, `funct3 = [14:12]`, `funct7_5 = [30]`. The signals `alu_kind` and `alu_op` stay inside.

## controller

Decodes the opcode only.

| Opcode | Value | reg_write | imm_src | alu_src | a_sel | alu_kind | mem_write | mem_read | result_src | branch | jal | jalr |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| R | 0110011 | 1 | - | rs2 | rs1 | funct | 0 | 0 | ALU | 0 | 0 | 0 |
| I-ALU | 0010011 | 1 | I | imm | rs1 | funct | 0 | 0 | ALU | 0 | 0 | 0 |
| LOAD | 0000011 | 1 | I | imm | rs1 | ADD | 0 | **1** | load | 0 | 0 | 0 |
| STORE | 0100011 | 0 | S | imm | rs1 | ADD | 1 | 0 | - | 0 | 0 | 0 |
| BRANCH | 1100011 | 0 | B | rs2 | rs1 | branch | 0 | 0 | - | 1 | 0 | 0 |
| JAL | 1101111 | 1 | J | - | - | - | 0 | 0 | PC + 4 | 0 | 1 | 0 |
| JALR | 1100111 | 1 | I | imm | rs1 | ADD | 0 | 0 | PC + 4 | 0 | 0 | 1 |
| LUI | 0110111 | 1 | U | imm | zero | ADD | 0 | 0 | ALU | 0 | 0 | 0 |
| AUIPC | 0010111 | 1 | U | imm | PC | ADD | 0 | 0 | ALU | 0 | 0 | 0 |
| other | FENCE, SYSTEM, invalid | 0 | I | rs2 | zero | ADD | 0 | 0 | ALU | 0 | 0 | 0 |

- Every output gets a default before the `case`: no latches, and unknown opcodes do nothing.
- BRANCH and JAL set `imm_src` for the PC + imm adder in EX.
- funct3/funct7 validity is not checked.

## alu_decoder

| alu_kind | Condition | alu_op | Instructions |
|---|---|---|---|
| 00 ADD | - | ADD | Loads, stores, JALR, LUI, AUIPC |
| 01 branch | funct3[2:1] = 00 / 10 / 11 | SUB / SLT / SLTU | Branches: the ALU result is no longer used (branch_comparator decides); kept so `alu_op` stays defined |
| 10 funct | funct3 = 000 | `op_5 & funct7_5` ? SUB : ADD | ADD, SUB, ADDI |
| 10 funct | 001 | SLL | SLL, SLLI |
| 10 funct | 010 | SLT | SLT, SLTI |
| 10 funct | 011 | SLTU | SLTU, SLTIU |
| 10 funct | 100 | XOR | XOR, XORI |
| 10 funct | 101 | `funct7_5` ? SRA : SRL | SRL, SRA, SRLI, SRAI |
| 10 funct | 110 | OR | OR, ORI |
| 10 funct | 111 | AND | AND, ANDI |

**Why SUB needs `op_5`:** ADDI has no funct7; bit 30 belongs to its immediate (`addi x1, x0, -1` has bit 30 = 1). Shift-immediates do carry funct7 in bits [31:25], so SRA/SRAI use bit 30 alone.

## alu_ctrl

Turns the 4-bit `alu_op` into the 10-bit `alu_ctl` bundle in ID, so EX picks the ALU result with a short one-hot AND-OR instead of decoding `alu_op` on the critical path.

| alu_op | Operation | alu_ctl bits set |
|---|---|---|
| 0000 | ADD | [0] ARITH |
| 0001 | SUB | [0] ARITH, [5] SUB |
| 0010 | AND | [1] LOGIC, [7:6] = 00 |
| 0011 | OR | [1] LOGIC, [7:6] = 01 |
| 0100 | XOR | [1] LOGIC, [7:6] = 10 |
| 0101 | SLT | [2] CMP |
| 0110 | SLTU | [2] CMP, [8] UNSIGNED |
| 0111 | SLL | [3] SLL |
| 1000 | SRL | [4] SR |
| 1001 | SRA | [4] SR, [9] SRA |
| other | - | none (ALU result 0) |

## branch_logic

Runs in EX on the flags of `branch_comparator` (rs1 vs rs2).

| funct3 | Branch | Taken when |
|---|---|---|
| 000 | BEQ | eq |
| 001 | BNE | !eq |
| 100 | BLT | lt |
| 101 | BGE | !lt |
| 110 | BLTU | ltu |
| 111 | BGEU | !ltu |

```
cond  = funct3[2] ? (funct3[1] ? ltu : lt) : eq
taken = cond ^ funct3[0]
```

| Priority | Condition | pc_src |
|---|---|---|
| 1 | jalr | 10 |
| 2 | jal | 01 |
| 3 | branch & taken | 01 |
| 4 | otherwise | 00 |

Any `pc_src != 00` makes hazard_unit flush pr_if_id and pr_id_ex (2-cycle penalty).
