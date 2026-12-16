# Bus

**Folder:** `rtl/bus/` | **Module:** `bus_interconnect` | **Status:** Done: verified (40,080 checks)

Connects the core's data port (the only bus master) to the four slaves: data memory (RAM), GPIO, UART and timer. A simple zero-wait bus: every access completes in the same clock, because the single-cycle core cannot stall. There is no handshake.

![bus_interconnect](../svg/bus_interconnect_diagram.svg)

| Module | Instances | Role |
|---|---|---|
| `bus_decoder` | 1 | The memory map: address -> one-hot select per slave |
| `bus_gate` | 4 (one per slave) | Byte enables and read strobe reach only the selected slave |
| `bus_read_mux` | 1 | Read data of the selected slave -> core; 0 if none |

`addr` and `wdata` need no gating: `rv32i_soc` wires them from the core to every slave directly. A slave ignores them unless its gated `byte_en` or `re` is active.

## bus_interconnect ports

**Master side** (from `rv32i_core`):

| Port | Dir | Width | Core signal |
|---|---|---|---|
| `m_addr` | in | 32 | `dmem_addr` |
| `m_byte_en` | in | 4 | `dmem_byte_en` (0000 = no write) |
| `m_re` | in | 1 | `dmem_read` (1 during a load) |
| `m_rdata` | out | 32 | `dmem_rdata` |

**Slave side**, the same set for `ram`, `gpio`, `uart`, `timer`:

| Port | Dir | Width | Value |
|---|---|---|---|
| `<s>_sel` | out | 1 | Slave addressed (from bus_decoder) |
| `<s>_byte_en` | out | 4 | `m_byte_en` if selected, else 0000 |
| `<s>_re` | out | 1 | `m_re` if selected, else 0 |
| `<s>_rdata` | in | 32 | Slave read data |

## bus_decoder: the memory map

The decode is hierarchical: first RAM or I/O (addr[31]), then, inside I/O, which peripheral (addr[9:8]). All selects are computed in parallel (combinational).

| addr[31] | addr[9:8] | ram_sel | gpio_sel | uart_sel | timer_sel | Base address |
|---|---|---|---|---|---|---|
| 0 | any | 1 | 0 | 0 | 0 | `0x0000_0000` |
| 1 | 00 | 0 | 1 | 0 | 0 | `0x8000_0000` |
| 1 | 01 | 0 | 0 | 1 | 0 | `0x8000_0100` |
| 1 | 10 | 0 | 0 | 0 | 1 | `0x8000_0200` |
| 1 | 11 | 0 | 0 | 0 | 0 | unmapped |

At most one select is 1. The memory map lives only in this module: adding a peripheral means one more select here, one more `bus_gate`, and one more term in `bus_read_mux`.

**Why bit 31:** it halves the address space (RAM below `0x8000_0000`, I/O above), the RAM never uses it, and it lets programs reach I/O with a negative offset from x0 (`sw x6, -2048(x0)` = GPIO). Note that many RISC-V systems (Spike, QEMU virt) put RAM at `0x8000_0000`; this SoC uses its own linker scripts, so that convention does not apply.

## bus_gate

```
byte_en = m_byte_en & {4{sel}}
re      = m_re & sel
```

Without gating, a store to the UART would also write the GPIO or the RAM (the RAM decodes only addr[9:2]).

## bus_read_mux

One-hot AND-OR: each slave's `rdata` is masked by its select and all four are ORed. With no select (unmapped block), the result is 0 automatically.

## Read strobe (re)

The address is on the bus every cycle (it is the ALU result), so a slave cannot tell a load from an ALU result that happens to equal its address (for example `lui x5, 0x80000` puts `0x8000_0000` on the bus). `re` is 1 only during loads: the controller's `mem_read` output, brought out of the core as `dmem_read = mem_read & ~rst`. Peripherals use `sel & re` for reads with side effects (UART: reading DATA clears RX_VALID).

## Timing

The decoder and read mux sit on the load path, the critical path of the core. Adding the bus raised the logic depth from 16 to 18 levels (Fmax from about 15.2 to about 14 MHz, synthesis estimates, falling-edge fetch). With the rising-edge fetch the load path has the full period: 17.40 MHz after place & route.

## Verification

`sim/bus_interconnect_tb.sv`: 20 directed accesses (every region, the unmapped hole, aliases such as `0xFFFF_F800`, the old I/O base `0x1000_0000` now going to RAM) and 10,000 random accesses against a reference model; checks selects, gated byte enables, gated read strobes and read data. **PASS: 40,080 checks.**
