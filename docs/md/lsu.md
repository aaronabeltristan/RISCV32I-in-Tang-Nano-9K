# Load/store unit

**Folder:** `rtl/lsu/` · **Status:** ✅ complete for aligned accesses

![lsu](../svg/lsu_diagram.svg)

| Module | Role |
|---|---|
| `lsu` | Wrapper; the only boundary between the core and data memory |
| `store_unit` | SB/SH/SW → lane-placed write data and byte enables |
| `load_unit` | LB/LH/LW/LBU/LHU → selected bytes, sign- or zero-extended |

## lsu

| Port | Dir | Width | Side | Description |
|---|---|---|---|---|
| `mem_write` | in | 1 | core | Store (gated with `~rst` in the core) |
| `funct3` | in | 3 | core | Size and signedness |
| `addr` | in | 32 | core | Byte address (ALU result) |
| `store_data` | in | 32 | core | rs2 |
| `load_data` | out | 32 | core | Value for rd |
| `mem_rdata` | in | 32 | memory | Word read |
| `mem_addr` | out | 32 | memory | Byte address (passed through) |
| `mem_wdata` | out | 32 | memory | Lane-placed write data |
| `mem_byte_en` | out | 4 | memory | Lane write enables |

The byte offset `addr[1:0]` is used only inside the LSU; the memory uses the word index.

## store_unit

| mem_write | funct3 | wdata | byte_en |
|---|---|---|---|
| 0 | — | store_data | 0000 |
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
| 010 | LW | [31:0] | — |
| 100 | LBU | byte `addr_lo` | zero |
| 101 | LHU | addr_lo[1] ? [31:16] : [15:0] | zero |
| other | — | — | `'x` |

Example: byte 0xFD gives 0xFFFFFFFD with LB and 0x000000FD with LBU.

## Not implemented

Misaligned accesses: halfwords ignore `addr[0]`, words ignore `addr[1:0]`, so a misaligned access silently uses the aligned location. The spec requires either support or an exception.
