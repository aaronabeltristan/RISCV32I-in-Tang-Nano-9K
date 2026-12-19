# Verification

**Folders:** `sim/`, `program/`, `tests/official/` | **Status:** Done: all unit tests, core programs (incl. the 85-check program7), SoC programs and official tests pass on the v2 pipelined RTL

## Unit testbenches (`sim/`)

| Testbench | Module | Method | Result |
|---|---|---|---|
| `alu_tb.sv` | alu (through alu_ctrl) | Random and corner-case operands | PASS, ~40,000 checks |
| `imm_generator_tb.sv` | imm_generator | All five formats | PASS, 5,017 checks |
| `regfile_tb.sv` | regfile | Writes, reads, x0 | PASS |
| `store_unit_tb.sv` | store_unit | Every size, offset, many values | PASS, ~25,640 checks |
| `load_unit_tb.sv` | load_unit | Every load type and offset | PASS, ~10,029 checks |
| `instruction_memory_tb.sv` | instruction_memory | Rising-edge read, word addressing, address bits | PASS, 18 checks |
| `bus_interconnect_tb.sv` | bus_interconnect | 20 directed + 10,000 random accesses vs. a reference model; RAM side in the request cycle, I/O side and read data one cycle later | PASS |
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
| 6 | `program6.hex` | Wrong-path instructions after a taken branch must not write (written for the first pipeline register) | PASS |
| 7 | `program7.hex` (493 words, source `program7.S`) | Self-checking core test, 85 checks (see below) | PASS |

The traces print, every cycle, the instruction in EX (PC, `pc_src`, byte enables, stall) and in MEM (register write, `rd`, result). The end-of-program PC check accepts 0xB0..0xB8, because the fetch keeps cycling through the end loop and its two flushed followers.

### program7: self-checking core test

Each check puts its number in x31, computes a value and branches to `fail` on a wrong result. Pass: x30 = 1, x31 = 85, x28 = 0 (no wrong-path instruction ran), 0x600DC0DE at 0x3FC. Fail: x29 = number of the failing check. About 512 cycles.

| Checks | Covers |
|---|---|
| 1-3 | Branch sanity (everything else relies on beq / bne) |
| 4-27 | Every R-type and I-type ALU operation at edge values (overflow, shift by 0/31/33, signed vs unsigned) |
| 28-30 | LUI, AUIPC, x0 stays 0 |
| 31-38 | Forwarding: from EX, from MEM, from the register file, EX over MEM, both operands, into a branch |
| 39-45 | JAL / JALR link and target (offset, odd target, rd = rs1), wrong-path branches flushed, backward loop |
| 46-55 | All six branches, taken and not taken, signed / unsigned boundaries |
| 56-61 | Every load and store size and lane, sign and zero extension |
| 62-75 | Load-use on rs1, rs2, both, store data, store address, load address, branch, JALR; load data from MEM; load into x0; EX over a load in MEM |
| 76-78 | Link value read by the very next instruction at a JAL / JALR target |
| 79-83 | Immediate bits that look like a register just written (addi, lui, auipc, lw): no false forwarding; a false load-use stall only costs a cycle |
| 84-85 | Wrong-path counter, x0 |

**Does it catch bugs?** Injected one at a time into a cycle-accurate copy of the RTL, each of these faults made program7 fail: no load-use stall, no bubble, PC not held, MEM forwarding winning over EX, no EX or no MEM forwarding, missing flushes, forwarding x0, JALR keeping bit 0, SLT / SLTU swapped, SRA as SRL, SUB as ADD, XOR as OR, forwarding not masked by `a_sel` or `alu_src`, the link value taken from the ALU instead of PC + 4. Checks 76-83 also catch their target faults on their own. Lesson from writing them: an expected value built with `li` can carry the same bug as the instruction under test (same bit pattern), so those expected values are built from `addi` + shift.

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

Each test stops when its first ECALL reaches MEM (every older instruction has written its register); x3 (gp) = 1 means pass, 2n + 1 means case n failed. On the pipeline the 40 tests take 15,270 cycles for 12,998 instructions (1.17 cycles per instruction: branch penalty and load-use stalls).

Run: `.\tests\official\run_official.ps1`. Details: `tests/official/README.md`.

**Fetch check:** `rv32i_core_tb`, `rv32i_soc_tb` and the official testbench compare the instruction with the memory word at `pc_current` every cycle. A mismatch (fetch wired to the wrong PC, missing reset mux) stops the run at the first wrong cycle.

## Hardware

| Program | Result |
|---|---|
| `program5.hex` on the Tang Nano 9K (12 MHz), v1 single-cycle | Passed: UART prints F(0)-F(47) correctly, LED0 toggles |
| v2 pipelined core on the board | Not yet tested |

## Not verified yet

| Area | Reason |
|---|---|
| v2 on the board | RTL simulation only so far |
| ECALL / EBREAK traps | Not implemented |
| Misaligned accesses | Not supported |
| Board top (PLL) | Gowin primitive; not simulated with Icarus |
| GPIO input and UART RX on the board | Simulated only; program5 uses UART TX, timer and GPIO output |
