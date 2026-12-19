# RV32I SoC on the Tang Nano 9K

4-stage pipelined RV32I processor in SystemVerilog, built into a small SoC (memory-mapped GPIO, UART and timer) for the Sipeed Tang Nano 9K (Gowin GW1NR-LV9QN88PC6/I5). Pipeline: IF | ID | EX | MEM, with forwarding, a 1-cycle load-use stall and a 2-cycle branch penalty. The board clock is **50.14 MHz** (27 MHz crystal x 13 / 7 through the on-chip PLL). Place & route reaches **52.76 MHz** (worst case), and the official tests run at **1.17 cycles per instruction**: about **43 million instructions per second**, 3.6x the single-cycle v1 on the board.

**Version:** v2.1 in progress (pipelined, RTL simulations pass, timing closed at 50.14 MHz; the 50.14 MHz build is not yet tested on the board). The single-cycle v1 ran on the board and is tagged `v1.0.1-single-cycle`; every change since then is listed in [CHANGELOG.md](CHANGELOG.md).

**v1 on the board:** `program/program5` computes the Fibonacci sequence F(0)-F(47) and prints it over the **UART** (115200 baud, 8N1) to a PC terminal through the board's USB serial port, one line every 250 ms, with LED0 toggling on each line.

The documentation in `docs/` covers what is implemented in `rtl/`, section by section: one page per part in `docs/md/`, with its diagram in `docs/svg/`.

A browser simulator was also developed with Vite and TypeScript: [RISCV32I Simulator](https://aaronabeltristan.github.io/RISCV32I-in-Tang-Nano-9K/app/). Its model is still the single-cycle v1.

## Diagrams

**System: board top, SoC, bus and peripherals** (`docs/svg/rv32i_soc_diagram.svg`)

![RV32I SoC on the Tang Nano 9K](docs/svg/rv32i_soc_diagram.svg)

**Core, stage by stage** (`docs/svg/rv32i_core_block_diagram.svg`): the four stages, the pipeline registers and the hazard unit.

![RV32I 4-stage core, overview](docs/svg/rv32i_core_block_diagram.svg)

**Core, every signal** (`docs/svg/rv32i_core_pipeline_diagram.svg`): datapath, control, forwarding, flushes and the memory interfaces.

![RV32I 4-stage core, detail](docs/svg/rv32i_core_pipeline_diagram.svg)

## Implementation status

| Section | Folder | Document | Status |
|---|---|---|---|
| Core | `rtl/core/`, `rtl/hazard/` | [core.md](docs/md/core.md) | Done: 4-stage pipeline, forwarding, load-use stall, flushes |
| Control unit | `rtl/control_unit/` | [control_unit.md](docs/md/control_unit.md) | Done: all RV32I opcodes decoded once, in ID |
| Datapath | `rtl/datapath/` | [datapath.md](docs/md/datapath.md) | Done: PC, adders, pipeline registers, operand select, register file, ALU, branch comparator |
| Load/store | `rtl/lsu/` | [lsu.md](docs/md/lsu.md) | Done for aligned accesses: store unit in EX, load unit in MEM |
| Memories | `rtl/memory/` | [memory.md](docs/md/memory.md) | Done: instruction memory 4 KB and data memory 1 KB, both block RAM with a synchronous read |
| Bus | `rtl/bus/` | [bus.md](docs/md/bus.md) | Done: decode in EX, registered I/O request, read data in MEM |
| Peripherals | `rtl/periph/` | [periph.md](docs/md/periph.md) | Done: GPIO (32-bit, direction register), UART (8N1, 6 baud rates, 13-bit divider), timer (prescaler, compare) |
| SoC | `rtl/soc/` | [soc.md](docs/md/soc.md) | Done: core, memories, bus, peripherals, reset synchroniser |
| Board | `rtl/board/`, `constraints/` | [board.md](docs/md/board.md) | Done: PLL (50.14 MHz), pins and timing constraints (over-constrained to 100 MHz); Fmax 52.76 MHz. v1 ran on the board |
| Verification | `sim/`, `tests/`, `program/` | [verification.md](docs/md/verification.md) | Done: unit tests, core and SoC programs, self-checking core test (85 checks), official riscv-tests 40/40 |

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

## Pipeline

| Stage | Does | Hazard handling |
|---|---|---|
| IF | PC, PC + 4, PC mux; instruction memory reads the next PC on the rising edge | Holds on a load-use stall |
| ID | Decode once (control_unit + alu_ctrl), immediate, register file read, forwarding, ALU operand select | Takes EX / MEM results through forwarding; flushed on a redirect |
| EX | ALU, address adder (rs1 + imm), branch comparator + branch_logic, PC + imm, PC + 4, store unit; issues the data request | Resolves branches and jumps (2-cycle penalty) |
| MEM | Data memory / I/O answer, load unit, result mux, register write | Its result is forwarded to ID |

| Case | Cost |
|---|---|
| Dependent instruction right after an ALU instruction | None (forwarded from EX) |
| Dependent instruction right after a load | 1 stall cycle |
| Taken branch, JAL, JALR | 2 cycles (two wrong-path instructions flushed) |
| Official tests, measured | 15,270 cycles for 12,998 instructions (1.17 cycles per instruction) |

## Module hierarchy

```
tang_nano_9k_top                 rtl/board/tang_nano_9k_top.sv
|-- rPLL                         Gowin primitive: 27 MHz -> 50.14 MHz
|-- gpio_tristate                rtl/periph/gpio/gpio_tristate.sv   (7 pins)
`-- rv32i_soc                    rtl/soc/rv32i_soc.sv
    |-- rst_synchronizer         rtl/soc/rst_synchronizer.sv
    |-- rv32i_core               rtl/core/rv32i_core.sv
    |   |-- IF
    |   |   |-- program_counter  rtl/datapath/program_counter.sv
    |   |   |-- pc_adder         rtl/datapath/pc_adder.sv        (PC + 4)
    |   |   |-- mux3             rtl/datapath/mux3.sv            (PC mux)
    |   |   `-- mux2             rtl/datapath/mux2.sv            (fetch address during a stall)
    |   |-- pr_if_id             rtl/datapath/pr_if_id.sv
    |   |-- ID
    |   |   |-- control_unit     rtl/control_unit/control_unit.sv
    |   |   |   |-- controller   rtl/control_unit/controller.sv
    |   |   |   |-- alu_decoder  rtl/control_unit/alu_decoder.sv
    |   |   |   `-- alu_ctrl     rtl/control_unit/alu_ctrl.sv
    |   |   |-- imm_generator    rtl/datapath/imm_generator.sv
    |   |   |-- regfile          rtl/datapath/regfile.sv
    |   |   `-- mux2 x9, mux3    forwarding + operand select
    |   |-- pr_id_ex             rtl/datapath/pr_id_ex.sv
    |   |-- EX
    |   |   |-- alu              rtl/datapath/alu.sv
    |   |   |-- branch_comparator rtl/datapath/branch_comparator.sv
    |   |   |-- branch_logic     rtl/control_unit/branch_logic.sv
    |   |   |-- pc_adder x3      rtl/datapath/pc_adder.sv        (PC + imm, PC + 4, rs1 + imm)
    |   |   |-- jalr_mask        rtl/datapath/jalr_mask.sv
    |   |   `-- store_unit       rtl/lsu/store_unit.sv
    |   |-- pr_ex_mem            rtl/datapath/pr_ex_mem.sv
    |   |-- MEM
    |   |   |-- load_unit        rtl/lsu/load_unit.sv
    |   |   `-- mux3             rtl/datapath/mux3.sv            (result mux)
    |   `-- hazard_unit          rtl/hazard/hazard_unit.sv
    |-- instruction_memory       rtl/memory/instruction_memory.sv
    |-- bus_interconnect         rtl/bus/bus_interconnect.sv
    |   |-- bus_decoder          rtl/bus/bus_decoder.sv          (in EX)
    |   |-- bus_gate   x4        rtl/bus/bus_gate.sv
    |   `-- bus_read_mux         rtl/bus/bus_read_mux.sv         (in MEM)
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

The stage groups (IF, ID, EX, MEM) are comments in `rv32i_core`, not modules.

## Memory map

| Region | Address | Decoded by | Size / registers |
|---|---|---|---|
| Instruction memory | `0x0000_0000` (PC) | next PC[11:2] | 1024 x 32 (4 KB); separate instruction port (Harvard) |
| RAM | `0x0000_0000`-`0x7FFF_FFFF` | addr[31] = 0, then addr[9:2] | 256 x 32 (1 KB); aliases every 1 KB |
| GPIO | `0x8000_0000` | addr[31] = 1, addr[9:8] = 00 | OUT, IN, DIR |
| UART | `0x8000_0100` | addr[31] = 1, addr[9:8] = 01 | DATA, STATUS, BAUD |
| Timer | `0x8000_0200` | addr[31] = 1, addr[9:8] = 10 | CTRL, COUNT, CMP, STATUS, PRESCALE |
| Unmapped | `0x8000_0300` | addr[31] = 1, addr[9:8] = 11 | Reads 0, writes ignored |

Partial decoding: only addr[31], addr[9:8] and the register bits addr[4:2] are compared, so regions alias. Every address with bit 31 set is I/O; for example GPIO is also at `0xFFFF_F800`, reachable in one instruction as `-2048(x0)`. A load or store issues its request in EX; RAM and I/O both answer in MEM. Register details: [periph.md](docs/md/periph.md).

## Shared encodings

Defined as `localparam`s or bit positions in more than one file; they must stay identical.

| Signal | Width | Encoding | Defined in |
|---|---|---|---|
| `a_sel` | 2 | 00 = 0, 01 = rs1, 10 = PC, 11 unused | controller, rv32i_core (operand select in ID) |
| `alu_src` | 1 | 0 = rs2, 1 = imm | controller, rv32i_core (operand select in ID) |
| `imm_src` | 3 | 000 I, 001 S, 010 B, 011 J, 100 U | controller, imm_generator |
| `alu_kind` | 2 | 00 ADD, 01 branch compare, 10 decode funct3, 11 unused | controller, alu_decoder |
| `alu_op` | 4 | 0000 ADD, 0001 SUB, 0010 AND, 0011 OR, 0100 XOR, 0101 SLT, 0110 SLTU, 0111 SLL, 1000 SRL, 1001 SRA | alu_decoder, alu_ctrl |
| `alu_ctl` | 10 | [4:0] one-hot ARITH / LOGIC / CMP / SLL / SR, [5] SUB, [7:6] logic op, [8] unsigned, [9] SRA | alu_ctrl, alu |
| `result_src` | 2 | 00 ALU, 01 load data, 10 PC + 4 | controller, rv32i_core (result mux in MEM) |
| `pc_src` | 2 | 00 PC + 4, 01 PC + imm, 10 JALR target | branch_logic, rv32i_core (PC mux), hazard_unit |
| `id_fwd_a`, `id_fwd_b` | 2 | 00 register file, 01 EX result, 10 MEM result | hazard_unit, rv32i_core |
| Memory map | - | addr[31], addr[9:8] | bus_decoder only |

Unused select value `11` gives `'x` in every `mux3` (don't care).

## Clocking and reset

| Item | Detail |
|---|---|
| System clock | 50.14 MHz from the rPLL (27 MHz x 13 / 7 = 50.142857 MHz; 50 MHz exactly would need a PFD below the 3 MHz minimum) |
| Rising edge | Everything: PC, pipeline registers, instruction and data memory reads, register file write, peripheral registers |
| Reset | Button `rst_n` AND PLL lock -> `rst_synchronizer` (2 FF) -> synchronous active-high `rst` for the core and peripherals. Starts in reset after configuration |
| Reset values | PC = 0; pipeline registers hold bubbles; bus strobes and selects 0; peripheral registers 0 (UART BAUD = 4); register file and memories are not cleared |

Changing the clock needs the three PLL settings and `CLK_FREQ` in `tang_nano_9k_top` (the UART baud table uses it), plus any program timing that assumes a clock: program5's timer prescaler still assumes 12 MHz, so at 50.14 MHz its lines come about 4.2x faster. The UART divider is 13 bits, enough for 9600 baud up to 78.6 MHz.

## Synthesis (GW1NR-9, top = tang_nano_9k_top, program5)

| Resource | Used | Device | % |
|---|---|---|---|
| Logic | 2,283 (1,733 LUT, 358 ALU, 32 RAM16) | 8,640 | 27% |
| Registers | 718 (709 logic FF, 9 I/O FF), 0 latches | 6,693 | 11% |
| BSRAM | 5 (data memory 4, one per byte lane; instruction memory 1) | 26 | 20% |
| Clock | 50.14 MHz from the PLL; timing constraint `clk_sys` = 100 MHz (deliberate over-constraint) | - | - |
| Fmax (after place & route, Place Option 2) | **52.76 MHz** | - | Worst path about 18.96 ns of 19.94 ns: about 1 ns of slack; hold clean |

The register file is forced into distributed RAM (`syn_ramstyle = "distributed_ram"`, 32 RAM16). The slowest path groups (about 19-21 ns) are all in the core: the EX forwarding loop (ALU -> last 2:1 mux in ID -> pr_id_ex), decode / immediate -> operand select in ID, and the MEM result into the register file write. Their delays are within about 1 ns of each other, so no single path dominates.

**Reading the timing report:** the `.sdc` declares the system clock as 100 MHz while the PLL makes 50.14 MHz. Setup slack and the red Fmax are measured against 100 MHz; a build is good for the board when **Actual Fmax >= 50.143 MHz** and **hold TNS = 0**. See [board.md](docs/md/board.md#timing-constraintstang_nano_9ksdc). Per-block breakdown: [soc.md](docs/md/soc.md). History of every step: [CHANGELOG.md](CHANGELOG.md).

## Performance

Speed is instructions per second, MHz / CPI, not MHz alone.

| Version | Clock on the board | CPI | Million instructions per second |
|---|---|---|---|
| v1 single-cycle | 12 MHz (Fmax 17.40 MHz) | 1 | 12 (17.4 at its Fmax) |
| **v2 pipeline** | **50.14 MHz** (Fmax 52.76 MHz) | **1.17** | **about 42.9** |

CPI is measured on the 40 official tests (15,270 cycles for 12,998 instructions): branch and jump flushes and load-use stalls add 0.17 cycles per instruction on average. v2 is about 3.6x v1 as run on the board, and about 2.5x v1 even at v1's Fmax.

## Design history

**Instruction fetch (v1).** Block RAM reads only on a clock edge. The first version read on the falling edge with address = PC, leaving the datapath half a cycle: 8.74 MHz after place & route, below 12 MHz. Reading on the rising edge with the **next PC** as address gives the full cycle: 17.40 MHz. The pipeline keeps this fetch scheme and adds a hold (the current PC is re-read during a stall).

**Pipelining (v2).** The pipeline was built one register at a time, measuring Fmax after each step. The main lessons:

| Step | Effect | Lesson |
|---|---|---|
| Decode in ID, controls carried in pr_id_ex | 17.50 -> 19.18 MHz | Carrying the instruction and decoding in EX keeps the decoder on the EX path |
| pr_ex_mem with synchronous data memory | -> 26.59 MHz | The load path (address -> RAM -> load unit) left EX |
| Register file forced to distributed RAM | 31.17 -> 35.59 MHz | Gowin had silently turned the async-read register file into block RAM and retimed it into EX |
| ALU operand select moved into ID, ordered by arrival time | 38.43 -> 45.22 MHz | The forwarding loop is the limit; the latest signal (EX result) must pass the fewest levels |
| Max Fanout 24 / 8 | No gain | The long routes were distance between blocks, not fanout |
| Forward only registered results | Rejected | About a third of instructions use EX forwarding; the stalls would cancel the clock gain |

**Reaching 50 MHz (v2.1).** No RTL change was needed for the core; the clock and the constraint did the work.

| Step | Effect | Lesson |
|---|---|---|
| PLL 12 -> 40.5 MHz, then 50.14 MHz | Fmax 45.22 -> 50.20 -> 54.33 MHz, same RTL | Gowin place & route is timing-driven: against 12 MHz (83 ns) every path passed with 60 ns to spare, so it did not optimise them. 45.22 MHz was a loose result, not the design's limit |
| UART divider 12 -> 13 bits | 54.33 -> 47.33 MHz, failed 50.14 | No UART path failed. A netlist change gives the placer a new starting point and the core landed worse: Fmax is a range (about 47-54 MHz), not one number |
| Over-constraint: `clk_sys` 100 MHz in the `.sdc` | 47.33 -> **52.76 MHz** (60 MHz gave 49.88) | A target well above reach made the placer work hardest on the core paths. The constraint no longer equals the real clock, so the report must be read against 50.143 MHz |

Details and the full Fmax table: [CHANGELOG.md](CHANGELOG.md).

## Known limitations

| Limitation | Consequence |
|---|---|
| ECALL / EBREAK do not trap | Not fully RV32I compliant |
| No CSRs, no interrupts | No trap handling; the timer MATCH flag and UART flags must be polled |
| Misaligned loads/stores use the aligned location | Wrong bytes, silently (spec: support or exception) |
| RAM 1 KB | Small programs only; global data and stack share it |
| The 50.14 MHz build not yet run on the board | Timing closed with about 1 ns of slack; the next RTL change can move Fmax by several MHz (fallback: 45.0 MHz = 27 x 5 / 3) |
| No branch prediction | Every taken branch and jump costs 2 cycles |
| Load-use stall compares rs1 and rs2 of every instruction | A few unnecessary stalls (0.03% of cycles on the official tests) |
| 7 of 32 GPIO bits on pins | Raise `GPIO_PINS` in the board top and add `.cst` lines for more |

## Simulation commands (from the project folder)

| Command | Runs |
|---|---|
| `.\run_sim.ps1 <module>_tb` | One unit testbench |
| `.\run_sim.ps1 rv32i_core_tb` | Core program test; `TEST = 1/2/3/6/7` in the testbench (7 = program7, 85 checks) |
| `.\run_sim.ps1 rv32i_soc_tb` | SoC program test; `TEST = 2/3/4` in the testbench |
| `.\tests\official\run_official.ps1` | All 40 official tests |
| add `-Waves` | Open GTKWave |

## References

1. S. L. Harris and D. Harris, *Digital Design and Computer Architecture, RISC-V Edition*. Morgan Kaufmann, 2021. ISBN 978-0-12-820064-3. Single-cycle and pipelined RISC-V microarchitecture: datapath, decoders, hazard unit.
2. D. A. Patterson and J. L. Hennessy, *Computer Organization and Design RISC-V Edition: The Hardware Software Interface*, 2nd ed. Morgan Kaufmann, 2020. ISBN 978-0-12-820331-6. RISC-V processor datapath, control and pipelining.
3. RISC-V Software Source, *riscv-tests*, commit 61d7d48. https://github.com/riscv-software-src/riscv-tests. Official rv32ui tests used in `tests/official/` (40/40 pass).
