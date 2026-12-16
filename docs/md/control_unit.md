# Control unit

**Folder:** `rtl/control_unit/` · **Status:** ✅ complete for RV32I

![control_unit](../svg/control_unit_diagram.svg)

| Module | Type | Role |
|---|---|---|
| `control_unit` | wrapper | Groups the three decoders; the core sees one block |
| `controller` | combinational | Opcode → datapath controls |
| `alu_decoder` | combinational | `alu_kind` + funct fields → `alu_op` |
| `branch_logic` | combinational | `branch`/`jal`/`jalr` + `zero` + funct3 → `pc_src` |

## control_unit

| Port | Dir | Width | Description |
|---|---|---|---|
| `instruction` | in | 32 | Current instruction |
| `zero` | in | 1 | ALU result == 0 |
| `reg_write` | out | 1 | Write rd |
| `imm_src` | out | 3 | Immediate format |
| `alu_src` | out | 1 | ALU B: 0 rdata2, 1 imm |
| `a_sel` | out | 2 | ALU A: 00 zero, 01 rdata1, 10 PC |
| `alu_op` | out | 4 | ALU operation |
| `mem_write` | out | 1 | Store |
| `mem_read` | out | 1 | Load (becomes the bus read strobe `dmem_read`) |
| `result_src` | out | 2 | 00 ALU, 01 load, 10 PC + 4 |
| `pc_src` | out | 2 | 00 PC + 4, 01 PC + imm, 10 JALR |

Fields used: `opcode = [6:0]`, `funct3 = [14:12]`, `funct7_5 = [30]`. The signals `alu_kind`, `branch`, `jal` and `jalr` stay inside.

## controller

Decodes the opcode only.

| Opcode | Value | reg_write | imm_src | alu_src | a_sel | alu_kind | mem_write | mem_read | result_src | branch | jal | jalr |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| R | 0110011 | 1 | — | rdata2 | rdata1 | funct | 0 | 0 | ALU | 0 | 0 | 0 |
| I-ALU | 0010011 | 1 | I | imm | rdata1 | funct | 0 | 0 | ALU | 0 | 0 | 0 |
| LOAD | 0000011 | 1 | I | imm | rdata1 | ADD | 0 | **1** | load | 0 | 0 | 0 |
| STORE | 0100011 | 0 | S | imm | rdata1 | ADD | 1 | 0 | — | 0 | 0 | 0 |
| BRANCH | 1100011 | 0 | B | rdata2 | rdata1 | branch | 0 | 0 | — | 1 | 0 | 0 |
| JAL | 1101111 | 1 | J | — | — | — | 0 | 0 | PC + 4 | 0 | 1 | 0 |
| JALR | 1100111 | 1 | I | imm | rdata1 | ADD | 0 | 0 | PC + 4 | 0 | 0 | 1 |
| LUI | 0110111 | 1 | U | imm | zero | ADD | 0 | 0 | ALU | 0 | 0 | 0 |
| AUIPC | 0010111 | 1 | U | imm | PC | ADD | 0 | 0 | ALU | 0 | 0 | 0 |
| other | FENCE, SYSTEM, invalid | 0 | I | rdata2 | zero | ADD | 0 | 0 | ALU | 0 | 0 | 0 |

- Every output gets a default before the `case`: no latches, and unknown opcodes do nothing.
- BRANCH and JAL set `imm_src` for the separate PC + imm adder.
- funct3/funct7 validity is not checked.
- LUI loads a constant from the instruction, not from memory: `mem_read` = 0. Only `OP_LOAD` reads memory.

## alu_decoder

| alu_kind | Condition | alu_op | Instructions |
|---|---|---|---|
| 00 ADD | — | ADD | Loads, stores, JALR, LUI, AUIPC |
| 01 branch | funct3[2:1] = 00 | SUB | BEQ, BNE |
| 01 branch | funct3[2:1] = 10 | SLT | BLT, BGE |
| 01 branch | funct3[2:1] = 11 | SLTU | BLTU, BGEU |
| 10 funct | funct3 = 000 | `op_5 & funct7_5` ? SUB : ADD | ADD, SUB, ADDI |
| 10 funct | 001 | SLL | SLL, SLLI |
| 10 funct | 010 | SLT | SLT, SLTI |
| 10 funct | 011 | SLTU | SLTU, SLTIU |
| 10 funct | 100 | XOR | XOR, XORI |
| 10 funct | 101 | `funct7_5` ? SRA : SRL | SRL, SRA, SRLI, SRAI |
| 10 funct | 110 | OR | OR, ORI |
| 10 funct | 111 | AND | AND, ANDI |

**Why SUB needs `op_5`:** ADDI has no funct7; bit 30 belongs to its immediate (`addi x1, x0, -1` has bit 30 = 1). Shift-immediates do carry funct7 in bits [31:25], so SRA/SRAI use bit 30 alone.

## branch_logic

| funct3 | Branch | ALU op | Taken when |
|---|---|---|---|
| 000 | BEQ | SUB | zero = 1 |
| 001 | BNE | SUB | zero = 0 |
| 100 | BLT | SLT | zero = 0 |
| 101 | BGE | SLT | zero = 1 |
| 110 | BLTU | SLTU | zero = 0 |
| 111 | BGEU | SLTU | zero = 1 |

```
taken = zero ^ funct3[0] ^ funct3[2]
```

`funct3[0]` inverts the condition within each pair; `funct3[2]` marks the compare branches, where "true" is a result of 1.

| Priority | Condition | pc_src |
|---|---|---|
| 1 | jalr | 10 |
| 2 | jal | 01 |
| 3 | branch & taken | 01 |
| 4 | otherwise | 00 |
