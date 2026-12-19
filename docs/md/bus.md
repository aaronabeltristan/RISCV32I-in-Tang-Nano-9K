# Bus

**Folder:** `rtl/bus/` | **Module:** `bus_interconnect` | **Status:** Done: verified with a reference model

Connects the core's data port (the only bus master) to the four slaves: data memory (RAM), GPIO, UART and timer. The core issues a request in EX; every slave answers one cycle later, in MEM. There is no handshake and no wait state.

![bus_interconnect](../svg/bus_interconnect_diagram.svg)

| Part | Stage | Role |
|---|---|---|
| `u_ex_decoder` (`bus_decoder`) | EX | The memory map: address -> one-hot select per slave |
| `u_ram_gate` (`bus_gate`) | EX | RAM byte enables and read strobe |
| Request register | EX -> MEM edge | I/O address, write data, byte enables, read strobe, and the four selects |
| `u_gpio_gate`, `u_uart_gate`, `u_timer_gate` (`bus_gate`) | MEM | Registered byte enables and read strobe reach only the selected I/O slave |
| `u_bus_read_mux` (`bus_read_mux`) | MEM | Read data of the slave addressed in EX -> core; 0 if none |

**Why two sides:** RAM is block RAM and registers the EX request itself. The I/O slaves are plain registers: with the request straight from EX, the ALU / address adder, the decode and each peripheral's write logic were one long path (28.15 MHz). Registering the I/O request moves the decode result and the peripheral logic into MEM (31.17 MHz). Both kinds of slave now answer in MEM, so the core sees one timing for all loads.

## bus_interconnect ports

**Master side** (from `rv32i_core`):

| Port | Dir | Width | Core signal |
|---|---|---|---|
| `clk`, `rst` | in | 1 | Clock; reset clears the registered strobes and selects |
| `m_addr` | in | 32 | `dmem_addr` (EX) |
| `m_wdata` | in | 32 | `dmem_wdata` (EX) |
| `m_byte_en` | in | 4 | `dmem_byte_en` (EX; 0000 = no write) |
| `m_re` | in | 1 | `dmem_read` (EX; 1 for a load) |
| `m_rdata` | out | 32 | `dmem_rdata` (MEM) |

**RAM side** (EX):

| Port | Dir | Width | Value |
|---|---|---|---|
| `ram_sel` | out | 1 | RAM addressed |
| `ram_byte_en` | out | 4 | `m_byte_en` if RAM is addressed, else 0000 |
| `ram_re` | out | 1 | `m_re` if RAM is addressed, else 0 |
| `ram_rdata` | in | 32 | RAM read data (already one cycle later) |

**I/O side** (MEM), the same set for `gpio`, `uart`, `timer`:

| Port | Dir | Width | Value |
|---|---|---|---|
| `io_addr`, `io_wdata` | out | 32 | Registered address and write data, to every I/O slave |
| `<s>_sel` | out | 1 | Registered select |
| `<s>_byte_en` | out | 4 | Registered byte enables if selected, else 0000 |
| `<s>_re` | out | 1 | Registered read strobe if selected, else 0 |
| `<s>_rdata` | in | 32 | Slave read data (combinational on `io_addr`) |

## bus_decoder: the memory map

The decode is hierarchical: first RAM or I/O (addr[31]), then, inside I/O, which peripheral (addr[9:8]). All selects are computed in parallel (combinational).

| addr[31] | addr[9:8] | ram_sel | gpio_sel | uart_sel | timer_sel | Base address |
|---|---|---|---|---|---|---|
| 0 | any | 1 | 0 | 0 | 0 | `0x0000_0000` |
| 1 | 00 | 0 | 1 | 0 | 0 | `0x8000_0000` |
| 1 | 01 | 0 | 0 | 1 | 0 | `0x8000_0100` |
| 1 | 10 | 0 | 0 | 0 | 1 | `0x8000_0200` |
| 1 | 11 | 0 | 0 | 0 | 0 | unmapped |

At most one select is 1. The memory map lives only in this module: adding a peripheral means one more select here, one more registered select, one more `bus_gate`, and one more term in `bus_read_mux`.

**Why bit 31:** it halves the address space (RAM below `0x8000_0000`, I/O above), the RAM never uses it, and it lets programs reach I/O with a negative offset from x0 (`sw x6, -2048(x0)` = GPIO). Many RISC-V systems (Spike, QEMU virt) put RAM at `0x8000_0000`; this SoC uses its own linker scripts, so that convention does not apply.

## bus_gate

```
byte_en = m_byte_en & {4{sel}}
re      = m_re & sel
```

Without gating, a store to the UART would also write the GPIO or the RAM (the RAM decodes only addr[9:2]).

## bus_read_mux

One-hot AND-OR: each slave's `rdata` is masked by its (registered) select and all four are ORed. With no select (unmapped block), the result is 0 automatically.

## Read strobe (re) and ordering

The address is on the bus every cycle, so a slave cannot tell a load from an unrelated address. `re` is 1 only for loads: the controller's `mem_read`, brought out of the core as `dmem_read = mem_read & ~rst`. Peripherals use `sel & re` for reads with side effects (UART: reading DATA clears RX_VALID); with the registered request this happens once, at the end of the load's MEM cycle, together with the data capture.

An I/O store writes at the end of its MEM cycle; the next instruction's I/O read happens in its own MEM cycle, one clock later, so it sees the new value. A load or store is never cancelled once it reaches EX (only younger instructions are flushed), so every request that reaches the bus is real.

## Verification

`sim/bus_interconnect_tb.sv`: 20 directed accesses (every region, the unmapped hole, aliases such as `0xFFFF_F800`, the old I/O base `0x1000_0000` now going to RAM) and 10,000 random accesses against a reference model. For each access it checks the RAM side in the request cycle, then, one clock later, `io_addr` / `io_wdata`, the I/O selects, the gated byte enables and read strobes, and the read data. **PASS.**
