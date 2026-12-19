# Memories

**Folder:** `rtl/memory/` | **Status:** Done

![memories](../svg/memory_diagram.svg)

| Module | Size | Read | Write | Maps to |
|---|---|---|---|---|
| `instruction_memory` | 1024 x 32 (4 KB) | Synchronous, rising edge, address = `instruction_addr` | None | Block RAM (1 BSRAM with program5) |
| `data_memory` | 256 x 32 (1 KB) | Synchronous, rising edge: the address comes from EX, the word is ready in MEM | Rising edge, per byte lane | Block RAM (4 BSRAM, one per byte lane); the RAM slave of the bus |

## instruction_memory

| Item | Value |
|---|---|
| Parameter | `MEM_FILE` (default `"program/program1.hex"`) |
| Ports | `clk`, `address [31:0]` (the core's `instruction_addr`), `instruction [31:0]` |
| Address decode | `address[11:2]` |
| Contents | `$readmemh(MEM_FILE, memory)` in an `initial` block; also initialises block RAM in synthesis |

**Rising-edge fetch:** block RAM reads only on a clock edge. The core drives `address` with the next PC (the PC mux output; the current PC during a load-use stall; 0 during reset), so on each rising edge the PC register and the memory capture the same address, and the instruction for the new PC is ready right after the edge. During a stall the same word is read again, so the instruction in IF does not change.

**History:** the first version read on the falling edge with address = PC, leaving the datapath only the second half of the cycle. After place & route that gave 8.74 MHz, below the 12 MHz target; the rising-edge version reached 17.40 MHz. Details: [README](../../README.md#design-history).

**Synthesis notes:**
- Gowin treats the never-written memory as a ROM and reads its contents; with very small programs it can build a LUT ROM instead of block RAM, and a program with no branches, jumps or memory accesses lets synthesis remove most of the core.
- Gowin synthesis resolves relative `$readmemh` paths from the Gowin project folder (`fpga/rv32i`), not from the project root: `program/program1.hex` failed (warning EX3988), `../../program/program5.hex` works. The SoC and board top use the `../../` form; testbenches override it with a root-relative path.

## data_memory

| Item | Value |
|---|---|
| Parameter | `WORDS` (default 256); `AW = $clog2(WORDS)` |
| Ports | `clk`, `addr [31:0]`, `wdata [31:0]`, `byte_en [3:0]`, `rdata [31:0]` |
| Storage | `lane0` ... `lane3`, each `WORDS x 8`; lane n = bits [8n+7:8n] |
| Address decode | `addr[AW+1:2]` = `addr[9:2]` |
| Write | Rising edge; lane n when `byte_en[n] = 1` |
| Read | Rising edge: `rdata <= {lane3, lane2, lane1, lane0}[index]` |
| Reset | None |

**In the SoC:** the RAM is selected when addr[31] = 0 ([bus.md](bus.md)). It gets `addr` and `wdata` from the core directly (the EX request) and `byte_en` through `bus_gate`; its `rdata` goes to `bus_read_mux` one cycle later (MEM). It ignores `sel` and `re` because reading RAM has no side effects.

**Why synchronous now:** in v1 a load had to finish in the same cycle, so the data memory used shadow SRAM with an asynchronous read, which also limited it to 256 words (1K words would need 32 Kbit, more than the device's 17,280 SSRAM bits). The pipeline gives the load a MEM stage, so the read can be registered: block RAM, a shorter EX path (the address-to-data path left EX: 19.18 -> 26.59 MHz), and room to grow beyond 1 KB.
