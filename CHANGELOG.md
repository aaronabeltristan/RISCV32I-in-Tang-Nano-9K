# Changelog

All notable changes to the RV32I SoC. Fmax figures are after place & route (Gowin, GW1NR-LV9 C6/I5, worst-case corner); the board clock is 12 MHz in every version.

## v2.0 (in progress, checkpoint 2026-12-19): 4-stage pipelined core

The single-cycle core became a 4-stage pipeline: **IF | pr_if_id | ID | pr_id_ex | EX | pr_ex_mem | MEM**. The ISA and the SoC interface are unchanged; the official riscv-tests still pass 40/40.

**Result:** Fmax 17.40 MHz -> **45.22 MHz** (2.6x). Programs take more cycles than on the single-cycle core (branch penalty, load-use stalls): about 1.17 cycles per instruction on the official tests, so the net speed-up at the same CPI is about 2.2x.

### Pipeline structure

| Stage | Contents |
|---|---|
| IF | PC, PC + 4, PC mux, fetch-address mux (current PC during a stall); instruction memory reads on the rising edge |
| ID | control_unit decodes every control once; immediate; register file read; forwarding from EX and MEM; ALU operand select |
| EX | ALU on registered operands; address adder (rs1 + imm); branch comparator + branch_logic; PC + imm, PC + 4; store unit; the data request leaves here |
| MEM | data memory / I/O answer; load unit; result mux; register write |

### Hazards (new module hazard_unit)
- Forwarding into ID from EX (ALU result) and MEM (result mux); EX wins over MEM; x0 is never forwarded.
- Load-use: 1-cycle stall (PC and pr_if_id hold, bubble into pr_id_ex).
- Taken branch, JAL, JALR resolved in EX: pr_if_id and pr_id_ex flushed, 2-cycle penalty.

### Added
- `rtl/datapath/pr_if_id.sv`, `pr_id_ex.sv`, `pr_ex_mem.sv`: pipeline registers (reset or flush loads a bubble: NOP, data 0, controls 0).
- `rtl/hazard/hazard_unit.sv`: forwarding selects, load-use stall, flushes.
- `rtl/datapath/branch_comparator.sv`: eq / lt / ltu on rs1, rs2 with one 33-bit subtractor; branches no longer use the ALU.
- `rtl/control_unit/alu_ctrl.sv`: decodes alu_op in ID into a 10-bit `alu_ctl` bundle (one-hot result group plus sub-selects).
- Address adder in EX (`u_ex_addr_adder`, a `pc_adder`): rs1 + imm for the data address, the JALR target and the store byte offset.
- `program/program7.S` / `.hex`: self-checking core test, 85 checks (ALU, branches, jumps, loads/stores, forwarding, load-use, flushes, link values at jump targets, immediate bits that look like registers). Core testbench TEST 7.
- `docs/svg/rv32i_core_pipeline_diagram.svg`.

### Changed
- `rv32i_core`: rewritten as the pipeline. Ports unchanged except the instruction input name (`if_instruction`); `instruction_addr` is the current PC during a load-use stall; `dmem_addr` is the address-adder output; `dmem_rdata` is used one cycle after the request.
- `control_unit`: runs in ID; outputs `alu_ctl` (instead of `alu_op`), `branch`, `jal`, `jalr`; no longer contains branch_logic and has no `zero` input.
- `branch_logic`: runs in EX; inputs `eq`, `lt`, `ltu` from branch_comparator instead of the ALU `zero` flag.
- `alu`: input `alu_ctl`; all groups computed in parallel (add/sub on one carry chain, logic, compare, shift left, one shifter for srl/sra) and picked by a one-hot AND-OR. `zero` is no longer used.
- ALU operand select (A: 0 / rs1 / PC, B: rs2 / imm) moved from EX into ID and merged with forwarding, ordered by arrival time so the EX result passes a single 2:1 mux; pr_id_ex carries the final operands.
- `program_counter`: new `stall` input (hold).
- `regfile`: `syn_ramstyle = "distributed_ram"` (see Fixed).
- `data_memory`: synchronous read (block RAM, 4 BSRAM); read data arrives in MEM.
- `bus_interconnect`: new `clk`, `rst`, `m_wdata`, `io_addr`, `io_wdata`. The slave selects are decoded in EX and registered with the I/O request (address, write data, byte enables, read strobe); GPIO, UART and timer act on the registered request in MEM. RAM takes the EX request directly.
- `rv32i_soc`: GPIO, UART and timer use `io_addr` / `io_wdata`.
- Testbenches: official tb detects ECALL in MEM; core and SoC tb traces and run lengths; bus tb checks the RAM side in the request cycle and the I/O side one cycle later; `sim/alu_tb.f` added (alu_tb decodes through alu_ctrl).
- Module headers rewritten for every changed module.

### Removed
- `rtl/lsu/lsu.sv`: the wrapper; `store_unit` now sits in EX and `load_unit` in MEM, both directly in the core.
- `rtl/datapath/if_id.sv`: replaced by `pr_if_id.sv`.
- The EX A/B operand muxes and the PC + 4 forwarding mux (when JAL/JALR is in EX the instruction in ID is always flushed, so the link value never needs forwarding from EX).

### Fixed
- Register file mapping: GowinSynthesis put the asynchronous-read register file into block RAM (synchronous read) and folded part of pr_id_ex into it, without a warning. That conversion cannot be checked by RTL simulation; a similar silent mapping gave wrong data on hardware in another project (LiteX). Forcing distributed RAM keeps the asynchronous read, and Fmax rose 31.17 -> 35.59 MHz.

### Fmax history

| Step | Fmax (MHz) |
|---|---|
| v1 single-cycle (rising-edge fetch) | 17.40 |
| + pr_if_id (2 stages) | ~18 |
| + pr_id_ex, controls decoded in EX (3 stages) | 17.50 |
| Controls decoded in ID | 19.18 |
| + pr_ex_mem, synchronous data memory (4 stages) | 26.59 |
| Branch comparator | 28.15 |
| Registered I/O request | 31.17 |
| Register file as distributed RAM | 35.59 |
| Address adder; I/O selects decoded in EX | 35.58 |
| ALU one-hot result select from ID | 37.58 |
| Place Option 2 (Gowin place & route setting) | 38.43 |
| ALU operand select in ID | **45.22** |

Tried and not kept: Max Fanout 24 and 8 (no gain; the long routes were distance, not fanout); forwarding only from registered results (higher clock, but about a third of instructions would stall).

### Resources (synthesis, board top, program5)

| Resource | v1.0.1 | v2.0 checkpoint |
|---|---|---|
| Logic | 3,085 (2,159 LUT, 158 ALU, 128 RAM16) | 2,273 (1,746 LUT, 335 ALU, 32 RAM16) |
| Registers | 348 | 716 |
| BSRAM | 2 (register file) | 5 (data memory 4, instruction memory 1) |

### Known gaps
- Not yet tested on the board.
- ECALL / EBREAK still execute as no-ops (no traps, no CSRs).
- Remaining paths toward 50 MHz: MEM load path, ALU shift loop, branch redirect (see README).

## v1.0.1-single-cycle

Same hardware as v1.0; full documentation with one page and one diagram per part.

## v1.0-single-cycle

Single-cycle RV32I SoC: riscv-tests rv32ui 40/40 (ECALL / EBREAK as no-ops), GPIO, UART, timer on a zero-wait bus, rPLL 27 -> 12 MHz. Instruction fetch moved from the falling edge (8.74 MHz) to the rising edge with the next PC as address (17.40 MHz). program5 (Fibonacci over UART) ran on the Tang Nano 9K.
