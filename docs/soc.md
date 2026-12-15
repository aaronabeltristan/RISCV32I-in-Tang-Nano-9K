# SoC

**Folder:** `rtl/soc/` · **Module:** `rv32i_soc` · **Status:** 🟡 core + memories only

## Implemented

| Item | Implementation |
|---|---|
| Core | `u_core` (rv32i_core) |
| Instruction memory | `u_imem`, `MEM_FILE = IMEM_FILE` |
| Data memory | `u_dmem`, `WORDS = DMEM_WORDS` |
| Debug outputs | `dbg_pc = pc_current`, `dbg_instruction = instruction` |

## Parameters

| Parameter | Current value | Description |
|---|---|---|
| `IMEM_FILE` | absolute path to `program/program3.hex` | Program loaded into instruction memory |
| `DMEM_WORDS` | 256 | Data memory size in words |

## Ports

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `rst` | in | 1 | Synchronous reset, active high |
| `dbg_pc` | out | 32 | Current PC |
| `dbg_instruction` | out | 32 | Current instruction |

**Why the debug outputs exist:** without an output, synthesis removes all logic, because nothing the CPU computes can leave the chip. `dbg_pc` alone keeps the whole core (PC ← branches ← registers ← ALU and loads ← stores). `dbg_instruction` is for observation only.

## Not implemented yet

| Item | Note |
|---|---|
| Memory-mapped I/O | No address decoder, no LED/UART/timer registers |
| Clock generation | No PLL; `clk` must come from outside |
| Reset synchroniser | `rst` must already be synchronous and active high; the board buttons are active low and asynchronous |
| Pin and timing constraints | No `.cst` / `.sdc` |
| Board fit | 66 I/O (2 in + 64 out) is more than the Tang Nano 9K exposes; place & route will fail with this port list |
