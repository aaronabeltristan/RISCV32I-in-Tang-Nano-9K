# program4: I/O test through the SoC bus (GPIO, timer, UART, unmapped hole)
    .text
    .globl _start
_start:
    lui   x5, 0x80000           # x5 = 0x8000_0000  GPIO base
    addi  x6, x5, 0x100         # x6 = 0x8000_0100  UART base
    addi  x7, x5, 0x200         # x7 = 0x8000_0200  timer base

    # ---------- GPIO: pins 7:0 outputs = 0xA5 ----------
    li    x8, 0xFF
    sw    x8, 8(x5)             # DIR = 0x0000_00FF
    li    x8, 0xA5
    sw    x8, 0(x5)             # OUT = 0x0000_00A5

    # ---------- timer: count every clock, compare 5 ----------
    sw    x0, 16(x7)            # PRESCALE = 0
    li    x8, 5
    sw    x8, 8(x7)             # CMP = 5
    li    x8, 1
    sw    x8, 0(x7)             # CTRL.EN = 1
    li    x9, 10
delay:
    addi  x9, x9, -1
    bnez  x9, delay
    lw    x11, 4(x7)            # COUNT (> 5)
    lw    x12, 12(x7)           # STATUS: MATCH = 1
    sw    x8, 12(x7)            # write 1: clear MATCH
    lw    x13, 12(x7)           # STATUS: 0

    # ---------- GPIO IN: outputs + external levels ----------
    lw    x10, 4(x5)            # IN

    # ---------- UART TX "OK" ----------
    li    x8, 0x4F              # 'O'
    sw    x8, 0(x6)
wait_tx1:
    lw    x9, 4(x6)
    andi  x9, x9, 1             # TX_BUSY
    bnez  x9, wait_tx1
    li    x8, 0x4B              # 'K'
    sw    x8, 0(x6)
wait_tx2:
    lw    x9, 4(x6)
    andi  x9, x9, 1
    bnez  x9, wait_tx2

    # ---------- UART RX: wait for a byte ----------
wait_rx:
    lw    x9, 4(x6)
    andi  x9, x9, 2             # RX_VALID
    beqz  x9, wait_rx
    lw    x14, 0(x6)            # received byte
    lw    x15, 4(x6)            # STATUS after the read: 0

    # ---------- unmapped I/O block reads 0 ----------
    lw    x16, 0x300(x5)

end:
    j     end
