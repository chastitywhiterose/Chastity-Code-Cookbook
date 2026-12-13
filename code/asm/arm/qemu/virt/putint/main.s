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

//now the program begins
main:

ldr x0,=string0
bl putstr //branch and link to putstr
ldr x0,=string1
bl putstr //branch and link to putstr
ldr x0,=string0
bl putstr //branch and link to putstr

//mov x0,1987
bl putint

halt:
    wfe
    b       halt

putstr:

add sp,sp, #-16     //subtract 16 from stack pointer
str x1, [sp]        //store x1 at address of sp
str x2, [sp,8]      //store x1 at address of sp+8

mov x2,x0           //mov x0 to x2 for string pointer
ldr x1, =0x09000000 //load x1 with UART address (0x09000000)

putstr_loop_beg:
ldrb w3,[x2] //Load Register Byte
add x2,x2,#1 //add 1 to our string index
cbz w3, putstr_loop_end //Compare and Branch on Zero byte read last
str     w3, [x1]
b putstr_loop_beg  //jump to start of the loop
putstr_loop_end:

ldr x1, [sp]        //load x1 from address of sp
ldr x2, [sp,#8]     //load x2 from address of sp+8
add sp,sp, #16     //add 16 to stack pointer

ret

putint:

add sp, sp, #-16

str lr, [sp]        //store lr at address of sp
str x0, [sp,8]      //store x0 at address of sp+8

#jal intstr
bl putstr

ldr lr, [sp]        //load lr from address of sp
ldr x0, [sp,#8]     //load x0 from address of sp+8
add sp, sp, #16

ret

.section .rodata

string0: .asciz "Hello, World of ARM Assembly!\n"
string1: .asciz "The putstr function is written!\n"

.section .bss
.align 16
.space 0x4000               // Reserve 16 KB for stack
stack_top:
