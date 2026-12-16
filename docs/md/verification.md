# Verification

**Folders:** `sim/`, `program/`, `tests/official/` | **Status:** Done: all unit tests, core programs, SoC programs and official tests passing

## Unit testbenches (`sim/`)

| Testbench | Module | Method | Result |
|---|---|---|---|
| `alu_tb.sv` | alu | Random and corner-case operands | PASS, ~40,000 checks |
| `imm_generator_tb.sv` | imm_generator | All five formats | PASS, 5,017 checks |
| `regfile_tb.sv` | regfile | Writes, reads, x0 | PASS |
| `store_unit_tb.sv` | store_unit | Every size, offset, many values | PASS, ~25,640 checks |
| `load_unit_tb.sv` | load_unit | Every load type and offset | PASS, ~10,029 checks |
| `instruction_memory_tb.sv` | instruction_memory | Rising-edge read, word addressing, address bits | PASS, 18 checks |
| `bus_interconnect_tb.sv` | bus_interconnect | 20 directed + 10,000 random accesses vs. a reference model | PASS, 40,080 checks |
| `gpio_tb.sv` | gpio, gpio_tristate | Directed + 2,000 random; simulated external device | PASS |
| `timer_tb.sv` | timer | Cycle-accurate model compared every clock; 3,000 random | PASS |
| `uart_tb.sv` | uart | Independent serial sender/receiver; three baud rates; error cases; loopback | PASS |

Run: `.\run_sim.ps1 <name>_tb` (file lists `sim/<name>_tb.f` where needed).

## Core programs (`sim/rv32i_core_tb.sv`)

| TEST | Program | Covers | Result |
|---|---|---|---|
| 1 | `program1.hex` (7 words) | ADD, ADDI, x0 stays 0 | PASS, 8 checks |
| 2 | `program2.hex` (32 words) | All R/I-type ALU ops, all load/store sizes, ADDI vs SUB | PASS, 30 checks |
| 3 | `program3.hex` (45 words) | Loop, 6 branches taken and 6 not taken, JAL/JALR, LUI, AUIPC, odd JALR target | PASS, 16 checks |

## SoC programs (`sim/rv32i_soc_tb.sv`)

The whole system: reset synchroniser, core, memories, bus, peripherals. `CLK_FREQ` is set to 1,152,000 in the testbench so the UART runs at 10 clocks per bit.

| TEST | Program | Covers | Result |
|---|---|---|---|
| 2 | `program2.hex` | RAM through the bus, partial stores (`ram_byte_en = 1000`), reset synchroniser timing | PASS, 31 checks |
| 3 | `program3.hex` | Control flow through the SoC | PASS, 17 checks |
| 4 | `program4.hex` (37 words, source `program4.S`) | GPIO DIR/OUT/IN, timer COUNT/MATCH/W1C, UART TX "OK" decoded on the pin, UART RX of a byte sent by the testbench, unmapped block reads 0 | PASS |

## Official tests (`tests/official/`)

riscv-tests rv32ui (riscv-software-src/riscv-tests, commit 61d7d48), compiled with code at 0x0000 and data at 0x10000 (RAM region after the bus change: addr[31] = 0).

| Result | Tests |
|---|---|
| **40 / 40 PASS** | add addi and andi auipc beq bge bgeu blt bltu bne fence jal jalr lb lbu lh lhu lui lw or ori sb sh simple sll slli slt slti sltiu sltu sra srai srl srli st_ld sub sw xor xori |
| Excluded | fence_i (needs self-modifying code), ld_st (1,036 words, too big), ma_data (misaligned access) |

Each test stops at its first ECALL; x3 (gp) = 1 means pass, 2n + 1 means case n failed. The cycle counts match a reference model exactly.

Run: `.\tests\official\run_official.ps1`. Details: `tests/official/README.md`.

**Fetch check:** `rv32i_core_tb`, `rv32i_soc_tb` and the official testbench compare the instruction with the memory word at `pc_current` every cycle. A mismatch (fetch wired to the wrong PC, missing reset mux) stops the run at the first wrong cycle.

## Hardware

| Program | Result |
|---|---|
| `program5.hex` on the Tang Nano 9K (12 MHz) | Passed: UART prints F(0)-F(47) correctly, LED0 toggles |

## Not verified yet

| Area | Reason |
|---|---|
| ECALL / EBREAK traps | Not implemented |
| Misaligned accesses | Not supported |
| Board top (PLL) | Gowin primitive; not simulated with Icarus |
| GPIO input and UART RX on the board | Simulated only; program5 uses UART TX, timer and GPIO output |
