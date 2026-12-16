# program5: Fibonacci over UART (board demo)
#
# Prints F(0) .. F(47) in decimal at 115200 baud (8N1), one line every
# 250 ms, then waits 2 s and starts again, forever. F(47) = 2971215073 is
# the largest Fibonacci number that fits in 32 bits (unsigned).
# LED0 (gpio[0], active low) toggles on every line as a heartbeat.
#
# Output:  F(0) = 0
#          F(1) = 1
#          ...
#          F(47) = 2971215073
#
# RV32I has no divide, so decimal digits come from repeated subtraction
# of powers of ten. The instruction memory cannot be read by loads
# (Harvard), so the power table is computed at startup and kept in RAM
# at 0x000-0x027: word i = 10^(9-i).  p*10 = (p << 3) + (p << 1).
#
# Registers
#   x5  GPIO base   0x8000_0000      x18 n        x19 F(n)    x20 F(n+1)
#   x6  UART base   0x8000_0100      x21 LED value
#   x7  timer base  0x8000_0200
#   x1  return address of print_dec / wait
#   x31 return address of putc (so print_dec can call it without a stack)

    .text
    .globl _start
_start:
    lui   x5, 0x80000           # GPIO  0x8000_0000
    addi  x6, x5, 0x100         # UART  0x8000_0100
    addi  x7, x5, 0x200         # timer 0x8000_0200

    # ---------- GPIO: LED0 output, on ----------
    li    x8, 1
    sw    x8, 8(x5)             # DIR = 1: gpio[0] is an output
    li    x21, 0
    sw    x21, 0(x5)            # OUT = 0: LED0 on (active low)

    # ---------- timer: 1 ms ticks, compare 250 ----------
    li    x8, 11999
    sw    x8, 16(x7)            # PRESCALE = 11999: 12 MHz / 12000 = 1 kHz
    li    x8, 250
    sw    x8, 8(x7)             # CMP = 250 ms
    li    x8, 1
    sw    x8, 0(x7)             # CTRL.EN = 1

    # ---------- powers of ten in RAM ----------
    li    x8, 1                 # p = 10^0
    li    x9, 36                # address of word 9
pow_loop:
    sw    x8, 0(x9)
    slli  x10, x8, 3            # p*8
    slli  x11, x8, 1            # p*2
    add   x8, x10, x11          # p*10
    addi  x9, x9, -4
    bge   x9, x0, pow_loop      # words 9 .. 0

    # ---------- main loop ----------
restart:
    li    x18, 0                # n = 0
    li    x19, 0                # F(0)
    li    x20, 1                # F(1)
line:
    li    x14, 'F'
    jal   x31, putc
    li    x14, '('
    jal   x31, putc
    mv    x10, x18
    jal   x1, print_dec         # n
    li    x14, ')'
    jal   x31, putc
    li    x14, ' '
    jal   x31, putc
    li    x14, '='
    jal   x31, putc
    li    x14, ' '
    jal   x31, putc
    mv    x10, x19
    jal   x1, print_dec         # F(n)
    li    x14, '\r'
    jal   x31, putc
    li    x14, '\n'
    jal   x31, putc

    xori  x21, x21, 1
    sw    x21, 0(x5)            # toggle LED0
    jal   x1, wait              # 250 ms

    li    x8, 47
    beq   x18, x8, done         # F(47) printed
    add   x8, x19, x20          # F(n+2)
    mv    x19, x20
    mv    x20, x8
    addi  x18, x18, 1
    j     line

done:
    li    x14, '\r'
    jal   x31, putc
    li    x14, '\n'
    jal   x31, putc
    li    x22, 8                # 8 x 250 ms = 2 s
pause:
    jal   x1, wait
    addi  x22, x22, -1
    bnez  x22, pause
    j     restart

# ---------- wait: one timer period (CMP ms) ----------
# clobbers x8
wait:
    sw    x0, 4(x7)             # COUNT = 0
    li    x8, 1
    sw    x8, 12(x7)            # clear MATCH (W1C)
wait_loop:
    lw    x8, 12(x7)
    andi  x8, x8, 1             # MATCH
    beqz  x8, wait_loop
    ret                         # jalr x0, 0(x1)

# ---------- print_dec: x10 as unsigned decimal, no leading zeros ----------
# clobbers x10-x13, x14, x15
print_dec:
    li    x11, 0                # table pointer (10^9 first)
    li    x12, 0                # 1 once a digit has been printed
    li    x13, 10               # digits left
digit:
    lw    x15, 0(x11)           # p = 10^k
    li    x14, '0'
sub_loop:
    bltu  x10, x15, sub_done    # unsigned: values reach 2^32 - 1
    sub   x10, x10, x15
    addi  x14, x14, 1           # next digit character
    j     sub_loop
sub_done:
    li    x15, '0'
    bne   x14, x15, emit        # digit not 0
    bnez  x12, emit             # zero inside the number
    li    x15, 1
    beq   x13, x15, emit        # last digit: print a single 0
    j     next
emit:
    li    x12, 1
    jal   x31, putc
next:
    addi  x11, x11, 4
    addi  x13, x13, -1
    bnez  x13, digit
    jalr  x0, 0(x1)

# ---------- putc: send x14 ----------
# waits until the transmitter is idle, then writes DATA; clobbers x15
putc:
    lw    x15, 4(x6)            # STATUS
    andi  x15, x15, 1           # TX_BUSY
    bnez  x15, putc
    sw    x14, 0(x6)            # DATA: start sending
    jalr  x0, 0(x31)
