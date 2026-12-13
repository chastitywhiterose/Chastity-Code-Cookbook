.section .text
.global _start

_start:
    // 1. Park secondary cores
    mrs     x0, mpidr_el1
    and     x0, x0, #0xFF
    cbz     x0, master_core

hang:
    wfe
    b       hang

master_core:
    // 2. Set up stack using a label in .bss
    ldr     x0, =stack_top
    mov     sp, x0

    // 3. Print string to PL011 UART (0x09000000)
    ldr     x1, =0x09000000
    ldr     x2, =message

print_loop:
    ldrb    w3, [x2], #1
    cbz     w3, halt
    str     w3, [x1]
    b       print_loop

halt:
    wfe
    b       halt

.section .rodata
message:
    .asciz "Hello, World of ARM Assembly!\n"

.section .bss
    .align 16
    .space 0x4000               // Reserve 16 KB for stack
stack_top:
