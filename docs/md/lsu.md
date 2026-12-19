# Load/store unit

**Folder:** `rtl/lsu/` | **Status:** Done for aligned accesses

![load / store](../svg/lsu_diagram.svg)

| Module | Stage | Role |
|---|---|---|
| `store_unit` | EX | SB/SH/SW -> lane-placed write data and byte enables |
| `load_unit` | MEM | LB/LH/LW/LBU/LHU -> selected bytes, sign- or zero-extended |

v1 had an `lsu` wrapper around both. In the pipeline the two halves work in different stages (a store's request leaves EX; a load's data arrives in MEM), so the wrapper was removed and both sit directly in the core.

## Data request (EX) and answer (MEM)

| Signal | Stage | Source |
|---|---|---|
| `dmem_addr` | EX | Address adder: rs1 + imm |
| `dmem_wdata`, `dmem_byte_en` | EX | `store_unit` (`mem_write & ~rst`, `funct3 = ex_instruction[14:12]`, byte offset = address[1:0], store data = forwarded rs2) |
| `dmem_read` | EX | `mem_read & ~rst` |
| `dmem_rdata` | MEM | The word one cycle after the request; `load_unit` uses `funct3 = mem_instruction[14:12]` and byte offset `mem_alu_res[1:0]` (the ALU computes the same rs1 + imm for loads) |

## store_unit

| mem_write | funct3 | wdata | byte_en |
|---|---|---|---|
| 0 | - | store_data | 0000 |
| 1 | 000 SB | `{4{store_data[7:0]}}` | `0001 << addr_lo` |
| 1 | 001 SH | `{2{store_data[15:0]}}` | addr_lo[1] ? 1100 : 0011 |
| 1 | 010 SW | store_data | 1111 |
| 1 | other | store_data | 0000 |

The data is copied into every lane it could go to, and `byte_en` picks the lanes that are written. This replaces a lane shifter with wiring. Little-endian.

## load_unit

| funct3 | Load | Selected bits | Extension |
|---|---|---|---|
| 000 | LB | byte `addr_lo` | sign |
| 001 | LH | addr_lo[1] ? [31:16] : [15:0] | sign |
| 010 | LW | [31:0] | - |
| 100 | LBU | byte `addr_lo` | zero |
| 101 | LHU | addr_lo[1] ? [31:16] : [15:0] | zero |
| other | - | - | `'x` |

Example: byte 0xFD gives 0xFFFFFFFD with LB and 0x000000FD with LBU. A load followed by an instruction that uses its result stalls one cycle; the value is then forwarded from MEM.

## Not implemented

Misaligned accesses: halfwords ignore `addr[0]`, words ignore `addr[1:0]`, so a misaligned access silently uses the aligned location. The spec requires either support or an exception.
