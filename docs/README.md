# RV32I Core: Documentation

Single-cycle RV32I processor in SystemVerilog for the Sipeed Tang Nano 9K (Gowin GW1NR-9).
Every instruction completes in one clock cycle. This folder documents what is implemented in `rtl/`, section by section.

## Block diagram

![RV32I single-cycle core](rv32i_core_block_diagram.svg)

`rv32i_core_block_diagram.svg`: datapath, control unit and both memories as implemented, with the mux select codes (PC mux, A mux, B mux, result mux) and the `jalr_mask` block.

## Implementation status

| Section | Folder | Document | Status |
|---|---|---|---|
| Core | `rtl/core/` | [core.md](core.md) | ✅ Complete: datapath and control wired, reset gating |
| Control unit | `rtl/control_unit/` | [control_unit.md](control_unit.md) | ✅ Complete: all RV32I opcodes decoded |
| Datapath | `rtl/datapath/` | [datapath.md](datapath.md) | ✅ Complete: PC, adders, muxes, JALR mask, immediates, register file, ALU |
| Load/store unit | `rtl/lsu/` | [lsu.md](lsu.md) | ✅ Complete for aligned accesses |
| Memories | `rtl/memory/` | [memory.md](memory.md) | ✅ Instruction memory 4 KB (block RAM), data memory 1 KB (shadow SRAM) |
| SoC | `rtl/soc/` | [soc.md](soc.md) | 🟡 Core + memories + debug outputs; no I/O, no clock/reset logic yet |
| Verification | `sim/`, `tests/` | [verification.md](verification.md) | ✅ Unit tests, 3 core programs, official riscv-tests 40/40 |

## ISA coverage

| Group | Instructions | Status |
|---|---|---|
| Register-register | ADD SUB AND OR XOR SLT SLTU SLL SRL SRA | ✅ |
| Register-immediate | ADDI ANDI ORI XORI SLTI SLTIU SLLI SRLI SRAI | ✅ |
| Loads | LB LH LW LBU LHU | ✅ aligned only |
| Stores | SB SH SW | ✅ aligned only |
| Branches | BEQ BNE BLT BGE BLTU BGEU | ✅ |
| Jumps | JAL JALR | ✅ |
| Upper immediate | LUI AUIPC | ✅ |
| FENCE | FENCE | ✅ as a no-op (correct for this core: no caches or buffers) |
| System | ECALL EBREAK | ❌ execute as no-ops; the spec requires a trap |
| Not part of RV32I | FENCE.I (Zifencei), CSR instructions (Zicsr), MRET | ❌ not implemented |

37 of 40 RV32I instructions fully implemented, FENCE correctly as a no-op, ECALL and EBREAK pending.

## Module hierarchy

```
rv32i_soc                        rtl/soc/rv32i_soc.sv
├── rv32i_core                   rtl/core/rv32i_core.sv
│   ├── control_unit             rtl/control_unit/control_unit.sv
│   │   ├── controller           rtl/control_unit/controller.sv
│   │   ├── alu_decoder          rtl/control_unit/alu_decoder.sv
│   │   └── branch_logic         rtl/control_unit/branch_logic.sv
│   ├── program_counter          rtl/datapath/program_counter.sv
│   ├── pc_adder   ×2            rtl/datapath/pc_adder.sv        (PC + 4, PC + imm)
│   ├── jalr_mask                rtl/datapath/jalr_mask.sv
│   ├── mux3       ×3            rtl/datapath/mux3.sv            (PC, A, result)
│   ├── mux2                     rtl/datapath/mux2.sv            (B)
│   ├── imm_generator            rtl/datapath/imm_generator.sv
│   ├── regfile                  rtl/datapath/regfile.sv
│   ├── alu                      rtl/datapath/alu.sv
│   └── lsu                      rtl/lsu/lsu.sv
│       ├── store_unit           rtl/lsu/store_unit.sv
│       └── load_unit            rtl/lsu/load_unit.sv
├── instruction_memory           rtl/memory/instruction_memory.sv
└── data_memory                  rtl/memory/data_memory.sv
```

## Memory map

| Space | Size | Decoded bits | Notes |
|---|---|---|---|
| Instruction memory | 1024 × 32 (4 KB) | PC[11:2] | Aliases every 4 KB. Reset vector 0x0000_0000 |
| Data memory | 256 × 32 (1 KB) | addr[9:2] | Aliases every 1 KB |
| I/O | — | — | None yet |

## Shared encodings

Defined as `localparam`s in more than one file; they must stay identical.

| Signal | Width | Encoding | Defined in |
|---|---|---|---|
| `a_sel` | 2 | 00 = 0, 01 = rdata1, 10 = PC, 11 unused | controller, rv32i_core (A mux) |
| `alu_src` | 1 | 0 = rdata2, 1 = imm | controller, rv32i_core (B mux) |
| `imm_src` | 3 | 000 I, 001 S, 010 B, 011 J, 100 U | controller, imm_generator |
| `alu_kind` | 2 | 00 ADD, 01 branch compare, 10 decode funct3, 11 unused | controller, alu_decoder |
| `alu_op` | 4 | 0000 ADD, 0001 SUB, 0010 AND, 0011 OR, 0100 XOR, 0101 SLT, 0110 SLTU, 0111 SLL, 1000 SRL, 1001 SRA | alu_decoder, alu |
| `result_src` | 2 | 00 ALU, 01 load data, 10 PC + 4 | controller, rv32i_core (result mux) |
| `pc_src` | 2 | 00 PC + 4, 01 PC + imm, 10 JALR target | branch_logic, rv32i_core (PC mux) |

Unused select value `11` gives `'x` in every `mux3` (don't care).

## Clocking and reset

| Element | Edge | Reset |
|---|---|---|
| program_counter | rising | synchronous, active high, PC → 0 |
| regfile write | rising | none |
| data_memory write | rising | none |
| instruction_memory read | **falling** | none (contents from `$readmemh`) |

- The instruction for the current PC appears at the falling edge, so the rest of the datapath has **half a clock period**.
- During reset the instruction at address 0 is still decoded; `reg_write` and `mem_write` are gated with `~rst`.

## Synthesis results (GW1NR-9, top = rv32i_soc, program3.hex)

| Resource | Used | Device | % |
|---|---|---|---|
| Logic | 2,343 (1,415 LUT, 64 ALU, 144 RAM16) | 8,640 | 28% |
| Registers | 63 FF, 0 latches | 6,843 | <1% |
| BSRAM | 2 (instruction memory, one register-file copy) | 26 | 8% |
| Fmax (synthesis estimate) | **14.45 MHz** | — | — |

Critical path: a load (falling edge → register file → ALU address → data memory → result mux → register file), about 34.6 ns, which must fit in half a period.

## Known limitations

| Limitation | Consequence |
|---|---|
| ECALL / EBREAK do not trap | Not fully RV32I compliant |
| No CSRs, no interrupts | No trap handling |
| Misaligned loads/stores use the aligned location | Wrong bytes, silently (spec: support or exception) |
| Data memory 1 KB | Small programs only; global data and stack share it |
| Falling-edge fetch | Fmax about 14 MHz; too slow for the 27 MHz crystal directly |
| No memory-mapped I/O | No LEDs, UART or timer; debug ports only |

## Simulation commands (from the project folder)

| Command | Runs |
|---|---|
| `.\run_sim.ps1 <module>_tb` | One unit testbench |
| `.\run_sim.ps1 rv32i_core_tb` | Core program test; choose `TEST = 1/2/3` in the testbench |
| `.\tests\official\run_official.ps1` | All 40 official tests |
| add `-Waves` | Open GTKWave |
