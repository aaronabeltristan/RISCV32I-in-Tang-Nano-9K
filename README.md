# RV32I SoC on the Tang Nano 9K

Single-cycle RV32I processor in SystemVerilog, built into a small SoC (memory-mapped GPIO, UART and timer on a simple bus) for the Sipeed Tang Nano 9K (Gowin GW1NR-LV9QN88PC6/I5). Every instruction completes in one clock cycle; the system clock is 12 MHz, generated from the 27 MHz crystal by the on-chip PLL.

**Runs on the board:** `program/program5` computes the Fibonacci sequence F(0)-F(47) and prints it over the **UART** (115200 baud, 8N1) to a PC terminal through the board's USB serial port, one line every 250 ms, with LED0 toggling on each line.

The documentation in `docs/` covers what is implemented in `rtl/`, section by section: one page per part in `docs/md/`, with its diagram in `docs/svg/`.

Simulator for the RISCV32I was also developed using Vite and TypeScript in which can be accessed through this link: [RISCV32I - Single Cycle Simulator](https://aaronabeltristan.github.io/RISCV32I-in-Tang-Nano-9K/app/).

## Diagrams

**System: board top, SoC, bus and peripherals** (`docs/svg/rv32i_soc_diagram.svg`)

![RV32I SoC on the Tang Nano 9K](docs/svg/rv32i_soc_diagram.svg)

**Inside the core** (`docs/svg/rv32i_core_block_diagram.svg`): datapath and control unit, with the mux select codes and the data bus port.

![RV32I single-cycle core](docs/svg/rv32i_core_block_diagram.svg)

**Bus** (`docs/svg/bus_interconnect_diagram.svg`): see [bus.md](docs/md/bus.md).

## Implementation status

| Section | Folder | Document | Status |
|---|---|---|---|
| Core | `rtl/core/` | [core.md](docs/md/core.md) | Done: datapath and control wired, reset gating, read strobe |
| Control unit | `rtl/control_unit/` | [control_unit.md](docs/md/control_unit.md) | Done: all RV32I opcodes decoded |
| Datapath | `rtl/datapath/` | [datapath.md](docs/md/datapath.md) | Done: PC, adders, muxes, JALR mask, immediates, register file, ALU |
| Load/store unit | `rtl/lsu/` | [lsu.md](docs/md/lsu.md) | Done for aligned accesses |
| Memories | `rtl/memory/` | [memory.md](docs/md/memory.md) | Done: Instruction memory 4 KB (block RAM, or LUT ROM for small programs), data memory 1 KB (shadow SRAM) |
| Bus | `rtl/bus/` | [bus.md](docs/md/bus.md) | Done: Decoder, per-slave gating, read mux |
| Peripherals | `rtl/periph/` | [periph.md](docs/md/periph.md) | Done: GPIO (32-bit, direction register), UART (8N1, 6 baud rates), timer (prescaler, compare) |
| SoC | `rtl/soc/` | [soc.md](docs/md/soc.md) | Done: Core, memories, bus, peripherals, reset synchroniser |
| Board | `rtl/board/`, `constraints/` | [board.md](docs/md/board.md) | Done: PLL (12 MHz), pins and timing constraints; place & route meets 12 MHz (17.40 MHz); runs on the board: program5 prints the Fibonacci sequence over UART, LED0 toggles |
| Verification | `sim/`, `tests/`, `program/` | [verification.md](docs/md/verification.md) | Done: Unit tests for every block, SoC programs (RAM, control flow, GPIO, timer, UART), official riscv-tests 40/40 |

## ISA coverage

| Group | Instructions | Status |
|---|---|---|
| Register-register | ADD SUB AND OR XOR SLT SLTU SLL SRL SRA | Done |
| Register-immediate | ADDI ANDI ORI XORI SLTI SLTIU SLLI SRLI SRAI | Done |
| Loads | LB LH LW LBU LHU | Done: aligned only |
| Stores | SB SH SW | Done: aligned only |
| Branches | BEQ BNE BLT BGE BLTU BGEU | Done |
| Jumps | JAL JALR | Done |
| Upper immediate | LUI AUIPC | Done |
| FENCE | FENCE | Done: as a no-op (correct for this core: no caches or buffers) |
| System | ECALL EBREAK | No: execute as no-ops; the spec requires a trap |
| Not part of RV32I | FENCE.I (Zifencei), CSR instructions (Zicsr), MRET | No: not implemented |

37 of 40 RV32I instructions fully implemented, FENCE correctly as a no-op, ECALL and EBREAK pending.

## Module hierarchy

```
tang_nano_9k_top                 rtl/board/tang_nano_9k_top.sv
|-- rPLL                         Gowin primitive: 27 MHz -> 12 MHz
|-- gpio_tristate                rtl/periph/gpio/gpio_tristate.sv   (7 pins)
`-- rv32i_soc                    rtl/soc/rv32i_soc.sv
    |-- rst_synchronizer         rtl/soc/rst_synchronizer.sv
    |-- rv32i_core               rtl/core/rv32i_core.sv
    |   |-- control_unit         rtl/control_unit/control_unit.sv
    |   |   |-- controller       rtl/control_unit/controller.sv
    |   |   |-- alu_decoder      rtl/control_unit/alu_decoder.sv
    |   |   `-- branch_logic     rtl/control_unit/branch_logic.sv
    |   |-- program_counter      rtl/datapath/program_counter.sv
    |   |-- pc_adder   x2        rtl/datapath/pc_adder.sv        (PC + 4, PC + imm)
    |   |-- jalr_mask            rtl/datapath/jalr_mask.sv
    |   |-- mux3       x3        rtl/datapath/mux3.sv            (PC, A, result)
    |   |-- mux2                 rtl/datapath/mux2.sv            (B)
    |   |-- imm_generator        rtl/datapath/imm_generator.sv
    |   |-- regfile              rtl/datapath/regfile.sv
    |   |-- alu                  rtl/datapath/alu.sv
    |   `-- lsu                  rtl/lsu/lsu.sv
    |       |-- store_unit       rtl/lsu/store_unit.sv
    |       `-- load_unit        rtl/lsu/load_unit.sv
    |-- instruction_memory       rtl/memory/instruction_memory.sv
    |-- bus_interconnect         rtl/bus/bus_interconnect.sv
    |   |-- bus_decoder          rtl/bus/bus_decoder.sv
    |   |-- bus_gate   x4        rtl/bus/bus_gate.sv
    |   `-- bus_read_mux         rtl/bus/bus_read_mux.sv
    |-- data_memory              rtl/memory/data_memory.sv
    |-- gpio                     rtl/periph/gpio/gpio.sv
    |-- uart                     rtl/periph/uart/uart.sv
    |   |-- baud_table           rtl/periph/uart/baud_table.sv
    |   |-- uart_tx              rtl/periph/uart/uart_tx.sv
    |   `-- uart_rx              rtl/periph/uart/uart_rx.sv
    `-- timer                    rtl/periph/timer/timer.sv
        |-- timer_prescaler      rtl/periph/timer/timer_prescaler.sv
        `-- timer_counter        rtl/periph/timer/timer_counter.sv

shared by the peripherals:  byte_reg (rtl/periph/common/byte_reg.sv), sync_2ff (rtl/periph/common/sync_2ff.sv)
```

## Memory map

| Region | Address | Decoded by | Size / registers |
|---|---|---|---|
| Instruction memory | `0x0000_0000` (PC) | next PC[11:2] | 1024 x 32 (4 KB); separate instruction port (Harvard) |
| RAM | `0x0000_0000`-`0x7FFF_FFFF` | addr[31] = 0, then addr[9:2] | 256 x 32 (1 KB); aliases every 1 KB |
| GPIO | `0x8000_0000` | addr[31] = 1, addr[9:8] = 00 | OUT, IN, DIR |
| UART | `0x8000_0100` | addr[31] = 1, addr[9:8] = 01 | DATA, STATUS, BAUD |
| Timer | `0x8000_0200` | addr[31] = 1, addr[9:8] = 10 | CTRL, COUNT, CMP, STATUS, PRESCALE |
| Unmapped | `0x8000_0300` | addr[31] = 1, addr[9:8] = 11 | Reads 0, writes ignored |

Partial decoding: only addr[31], addr[9:8] and the register bits addr[4:2] are compared, so regions alias. Every address with bit 31 set is I/O; for example GPIO is also at `0xFFFF_F800`, reachable in one instruction as `-2048(x0)`. Register details: [periph.md](docs/md/periph.md).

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
| Memory map | - | addr[31], addr[9:8] | bus_decoder only |

Unused select value `11` gives `'x` in every `mux3` (don't care).

## Clocking and reset

| Item | Detail |
|---|---|
| System clock | 12 MHz from the rPLL (27 MHz x 4 / 9) |
| Rising edge | Everything: PC, instruction memory read (address = next PC), register file, data memory, all peripheral registers. Every path has the **full period** |
| Reset | Button `rst_n` AND PLL lock -> `rst_synchronizer` (2 FF) -> synchronous active-high `rst` for the core and peripherals. Starts in reset after configuration |
| Reset values | PC = 0; peripheral registers 0 (UART BAUD = 4); register file and memories are not cleared |

## Synthesis (GW1NR-9, top = tang_nano_9k_top, program5)

| Resource | Used | Device | % |
|---|---|---|---|
| Logic | 3,085 (2,159 LUT, 158 ALU, 128 RAM16) | 8,640 | 36% |
| Registers | 348 FF, 0 latches | 6,693 | 6% |
| BSRAM | 2 (register file, one copy per read port) | 26 | 8% |
| Clock | 12 MHz (PLL output derived automatically) | - | - |
| Fmax (after place & route) | **17.40 MHz** | - | meets 12 MHz with ~45% margin |

The figures depend on the program: Gowin treats the instruction memory as a ROM and optimises the logic around its contents. Compared with the falling-edge build (program3: 2,990 logic, 398 FF, 144 RAM16): 50 fewer FF and 16 fewer RAM16, about 190 more LUT. Critical paths (full period): a load (instruction memory -> register file -> ALU address -> data memory -> result mux -> register file) and a branch (instruction memory -> register file -> ALU compare -> branch logic -> PC mux -> instruction memory address). Per-block breakdown: [soc.md](docs/md/soc.md).

## Design history: instruction fetch

Block RAM reads only on a clock edge, so a single-cycle core must decide when, within the cycle, the instruction arrives.

| Version | Fetch | Result |
|---|---|---|
| 1 (tried, replaced) | Falling edge, address = PC. The PC changes at the rising edge, the instruction appears at the falling edge, and the datapath gets only the **second half** of the cycle | Synthesis estimate 14.45 MHz, but after place & route **8.74 MHz**: below the 12 MHz target. Routing delay pushed the half-period load path to about 57 ns against 41.7 ns available |
| 2 (current) | Rising edge, address = **next PC** (PC mux output, 0 during reset). The PC register and the memory capture the same address on the same edge, so the instruction for the new PC is ready a clock-to-output delay after the edge | The datapath gets the **full** period. After place & route: **17.40 MHz**, +45% margin at 12 MHz |

Same logic depth, double the time: that is the whole gain. The instruction is still for the current PC in every cycle, so the ISA behaviour and all cycle counts (official tests included) are unchanged. Cost: the core needs a second instruction-port output (`instruction_addr`), and a pipelined core with stalls will need a hold on the memory read.

## Known limitations

| Limitation | Consequence |
|---|---|
| ECALL / EBREAK do not trap | Not fully RV32I compliant |
| No CSRs, no interrupts | No trap handling; the timer MATCH flag and UART flags must be polled |
| Misaligned loads/stores use the aligned location | Wrong bytes, silently (spec: support or exception) |
| RAM 1 KB | Small programs only; global data and stack share it |
| One instruction per clock | Fmax is set by the longest instruction (a load); a pipeline would raise it |
| 7 of 32 GPIO bits on pins | Raise `GPIO_PINS` in the board top and add `.cst` lines for more |

## Simulation commands (from the project folder)

| Command | Runs |
|---|---|
| `.\run_sim.ps1 <module>_tb` | One unit testbench |
| `.\run_sim.ps1 rv32i_core_tb` | Core program test; `TEST = 1/2/3` in the testbench |
| `.\run_sim.ps1 rv32i_soc_tb` | SoC program test; `TEST = 2/3/4` in the testbench |
| `.\tests\official\run_official.ps1` | All 40 official tests |
| add `-Waves` | Open GTKWave |

## References

1. S. L. Harris and D. Harris, *Digital Design and Computer Architecture, RISC-V Edition*. Morgan Kaufmann, 2021. ISBN 978-0-12-820064-3. Single-cycle RISC-V microarchitecture: datapath, main decoder and ALU decoder.
2. D. A. Patterson and J. L. Hennessy, *Computer Organization and Design RISC-V Edition: The Hardware Software Interface*, 2nd ed. Morgan Kaufmann, 2020. ISBN 978-0-12-820331-6. RISC-V processor datapath and control.
3. RISC-V Software Source, *riscv-tests*, commit 61d7d48. https://github.com/riscv-software-src/riscv-tests. Official rv32ui tests used in `tests/official/` (40/40 pass).
