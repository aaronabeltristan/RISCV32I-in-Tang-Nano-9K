# Memories

**Folder:** `rtl/memory/` · **Status:** ✅ implemented

| Module | Size | Read | Write | Maps to |
|---|---|---|---|---|
| `instruction_memory` | 1024 × 32 (4 KB) | Synchronous, **falling** edge | None | Block RAM (1 BSRAM, pROM) |
| `data_memory` | 256 × 32 (1 KB) | Asynchronous | Rising edge, per byte lane | Shadow SRAM (128 RAM16); the RAM slave of the bus |

## instruction_memory

| Item | Value |
|---|---|
| Parameter | `MEM_FILE` (default `"program/program1.hex"`) |
| Ports | `clk`, `address [31:0]`, `instruction [31:0]` |
| Address decode | `address[11:2]` |
| Contents | `$readmemh(MEM_FILE, memory)` in an `initial` block; also initialises block RAM in synthesis |

**Why the falling edge:** block RAM reads only on a clock edge. The PC changes at the rising edge, the instruction appears at the falling edge, and the datapath uses the second half of the cycle. Cost: about half the maximum clock frequency.

**Synthesis notes:**
- Gowin treats the never-written memory as a ROM and reads its contents. With a program that has no branches, jumps or memory accesses (`program1.hex`), synthesis proved most of the core unused and removed it. The SoC currently uses `program3.hex`.
- Gowin synthesis resolves relative `$readmemh` paths from the Gowin project folder (`fpga/rv32i`), not from the project root: `program/program1.hex` failed (warning EX3988), `../../program/program3.hex` works. The SoC and board top use the `../../` form; testbenches override it with a root-relative path.

## data_memory

| Item | Value |
|---|---|
| Parameter | `WORDS` (default 256); `AW = $clog2(WORDS)` |
| Ports | `clk`, `addr [31:0]`, `wdata [31:0]`, `byte_en [3:0]`, `rdata [31:0]` |
| Storage | `lane0` … `lane3`, each `WORDS × 8`; lane n = bits [8n+7:8n] |
| Address decode | `addr[AW+1:2]` = `addr[9:2]` |
| Write | Rising edge; lane n when `byte_en[n] = 1` |
| Read | Asynchronous: `{lane3, lane2, lane1, lane0}[index]` |
| Reset | None |

**In the SoC:** the RAM is selected when addr[31] = 0 ([bus.md](bus.md)). It gets `addr` and `wdata` from the core directly and `byte_en` through `bus_gate`; its `rdata` goes to `bus_read_mux`. It ignores `sel` and `re` because reading RAM has no side effects.

**Why asynchronous and 256 words:** loads must finish in the same cycle. Block RAM cannot read asynchronously, so this uses shadow SRAM. 1K words would need 32 Kbit, more than the device's 17,280 SSRAM bits. Synthesis: 128 RAM16 + 256 LUT (read mux).
