.section .text
.global _start

_start:

/*
 The beauty of the 3 instructions below is that if the core is core zero
 it will jump to master_core label, but all others will go to hang and be put to sleep
 This is similar to the "fork" Linux system call.
 Other cores are put to sleep because this is not an operating system and we don't need multitasking.
*/

mrs x0, mpidr_el1 //Move to Register from Special Register
and x0, x0, #0xFF 
cbz x0, master_core //Compare and Branch on Zero

hang:
wfe    //wait for event to lower power use
b hang //if other cores wake up, sleep them again

master_core:
ldr x0, =stack_top //assign stack to valid location in .bss section.
mov sp, x0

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
.asciz "The putstr function is written!\n"

.section .bss
    .align 16
    .space 0x4000               // Reserve 16 KB for stack
stack_top:
