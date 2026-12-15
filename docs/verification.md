# Verification

**Folders:** `sim/`, `program/`, `tests/official/` · **Status:** ✅ all passing

## Unit testbenches (`sim/`)

| Testbench | Module | Checks |
|---|---|---|
| `alu_tb.sv` | alu | ~40,000 |
| `imm_generator_tb.sv` | imm_generator | 5,017 |
| `regfile_tb.sv` | regfile | self-checking |
| `store_unit_tb.sv` | store_unit | ~25,640 |
| `load_unit_tb.sv` | load_unit | ~10,029 |
| `instruction_memory_tb.sv` | instruction_memory | self-checking |

Run: `.\run_sim.ps1 <name>_tb`

## Core programs (`sim/rv32i_core_tb.sv`, `program/`)

| TEST | Program | Covers | Result |
|---|---|---|---|
| 1 | `program1.hex` (7 words) | ADD, ADDI, x0 stays 0 | PASS, 8 checks |
| 2 | `program2.hex` (32 words) | All R/I-type ALU ops, all load/store sizes, ADDI vs SUB trap | PASS, 30 checks |
| 3 | `program3.hex` (45 words) | Loop, 6 branches taken and 6 not taken, JAL/JALR call and return, LUI, AUIPC, odd JALR target | PASS, 16 checks |

Run: set `TEST` in the testbench, then `.\run_sim.ps1 rv32i_core_tb`. File list: `sim/rv32i_core_tb.f`.

## Official tests (`tests/official/`)

riscv-tests rv32ui (riscv-software-src/riscv-tests, commit 61d7d48), compiled with code at 0x0000 and data at 0x10000.

| Result | Tests |
|---|---|
| **40 / 40 PASS** | add addi and andi auipc beq bge bgeu blt bltu bne fence jal jalr lb lbu lh lhu lui lw or ori sb sh simple sll slli slt slti sltiu sltu sra srai srl srli st_ld sub sw xor xori |
| Excluded | fence_i (needs self-modifying code), ld_st (1,036 words, too big), ma_data (misaligned access) |

Each test stops at its first ECALL; x3 (gp) = 1 means pass, 2n + 1 means case n failed. The cycle counts match a reference model exactly.

Run: `.\tests\official\run_official.ps1`. Details: `tests/official/README.md`.

## Not verified

| Area | Reason |
|---|---|
| ECALL / EBREAK traps | Not implemented |
| Misaligned accesses | Not supported |
| Hardware on the board | No I/O and no constraints yet; synthesis only |
| Timing after place & route | Only the synthesis estimate (14.45 MHz) |
