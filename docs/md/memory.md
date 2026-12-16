# Memories

**Folder:** `rtl/memory/` | **Status:** Done: implemented

![memories](../svg/memory_diagram.svg)

| Module | Size | Read | Write | Maps to |
|---|---|---|---|---|
| `instruction_memory` | 1024 x 32 (4 KB) | Synchronous, **rising** edge, address = next PC | None | Block RAM; Gowin builds a LUT ROM instead for small programs (program5: 372 LUT + 31 FF) |
| `data_memory` | 256 x 32 (1 KB) | Asynchronous | Rising edge, per byte lane | Shadow SRAM (128 RAM16); the RAM slave of the bus |

## instruction_memory

| Item | Value |
|---|---|
| Parameter | `MEM_FILE` (default `"program/program1.hex"`) |
| Ports | `clk`, `address [31:0]` (the core's `instruction_addr`), `instruction [31:0]` |
| Address decode | `address[11:2]` |
| Contents | `$readmemh(MEM_FILE, memory)` in an `initial` block; also initialises block RAM in synthesis |

**Rising-edge fetch:** block RAM reads only on a clock edge. The core drives `address` with the next PC (the PC mux output, 0 during reset), so on each rising edge the PC register and the memory capture the same address, and the instruction for the new PC is ready right after the edge. The datapath has the full cycle.

**History:** the first version read on the falling edge with address = PC, leaving the datapath only the second half of the cycle. After place & route that gave 8.74 MHz, below the 12 MHz target; the rising-edge version reached 17.40 MHz. Details: [README](../../README.md#design-history-instruction-fetch).

**Synthesis notes:**
- Gowin treats the never-written memory as a ROM and reads its contents. With a program that has no branches, jumps or memory accesses (`program1.hex`), synthesis proved most of the core unused and removed it. The SoC currently uses `program3.hex`.
- Gowin synthesis resolves relative `$readmemh` paths from the Gowin project folder (`fpga/rv32i`), not from the project root: `program/program1.hex` failed (warning EX3988), `../../program/program3.hex` works. The SoC and board top use the `../../` form; testbenches override it with a root-relative path.

## data_memory

| Item | Value |
|---|---|
| Parameter | `WORDS` (default 256); `AW = $clog2(WORDS)` |
| Ports | `clk`, `addr [31:0]`, `wdata [31:0]`, `byte_en [3:0]`, `rdata [31:0]` |
| Storage | `lane0` ... `lane3`, each `WORDS x 8`; lane n = bits [8n+7:8n] |
| Address decode | `addr[AW+1:2]` = `addr[9:2]` |
| Write | Rising edge; lane n when `byte_en[n] = 1` |
| Read | Asynchronous: `{lane3, lane2, lane1, lane0}[index]` |
| Reset | None |

**In the SoC:** the RAM is selected when addr[31] = 0 ([bus.md](bus.md)). It gets `addr` and `wdata` from the core directly and `byte_en` through `bus_gate`; its `rdata` goes to `bus_read_mux`. It ignores `sel` and `re` because reading RAM has no side effects.

**Why asynchronous and 256 words:** loads must finish in the same cycle. Block RAM cannot read asynchronously, so this uses shadow SRAM. 1K words would need 32 Kbit, more than the device's 17,280 SSRAM bits. Synthesis: 128 RAM16 + 256 LUT (read mux).
