.section .data //readable and writable data

//These variables are used by the intstr function to convert an integer to a string
//and what radix should be used as well as the width (how many leading zeros)

int_string: .space 64 //reserve space for up to 64 bits if printed in binary
int_end: .byte 0 //the terminating zero of the integer string
.balign 8
radix: .quad 2   //the radix the number will be shown in
int_width: .quad 1 //one digit by default

char:  .byte 0, 0 //temporary storage for putchar function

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

mov x0,#16    //set default radix at beginning of program  
ldr x1,=radix //load x1 with address of radix variable
str x0,[x1]   //save the new radix

ldr x0,=string0
bl putstr //branch and link to putstr
ldr x0,=string1
bl putstr //branch and link to putstr

mov x0,#0
loop0:

mov x2,#2
ldr x1,=radix     //load x1 with address of radix variable
str x2,[x1]       //save the new radix

mov x2,#8
ldr x1,=int_width //load x1 with address of radix variable
str x2,[x1]       //save the new radix

bl putint
bl putspace

mov x2,#16
ldr x1,=radix     //load x1 with address of radix variable
str x2,[x1]       //save the new radix

mov x2,#2
ldr x1,=int_width //load x1 with address of radix variable
str x2,[x1]       //save the new radix

bl putint
bl putspace

mov x2,#10
ldr x1,=radix     //load x1 with address of radix variable
str x2,[x1]       //save the new radix

mov x2,#3
ldr x1,=int_width //load x1 with address of radix variable
str x2,[x1]       //save the new radix

bl putint
bl putspace

cmp x0, 0x20
b.lt not_char
cmp x0, 0x7E
b.gt not_char

bl putchar

not_char:        #jump here if character is outside range to print

bl putline

add x0, x0, #1
cmp x0,#0x100
b.ne loop0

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
strb w3, [x1]
b putstr_loop_beg  //jump to start of the loop
putstr_loop_end:

ldr x1, [sp]        //load x1 from address of sp
ldr x2, [sp,#8]     //load x2 from address of sp+8
add sp,sp, #16     //add 16 to stack pointer

ret

/*
 The intstr function does several things at once and is the foundation for all integer output.
 It uses the global radix variable to know which radix or number base to use when turning the integer to a string
 It also uses the global int_width variable to determine how many leading zeros should be used for the string
 The purpose of this is to make numbers look good when lined up when they are printed in a list.
 radices 2 to 36 are supported. Digits higher than 9 will be capital letters
*/

intstr:

ldr x1,=radix     //load x1 with address of radix variable
ldr x2,[x1]       //load the radix into x2
mov x3,#1         //load current number of digits, always starts as 1
ldr x1,=int_width //load x1 with address of width variable
ldr x4,[x1]       //load int_width into x4 (x3 was skipped for a reason here)

ldr x1, =int_end   //x1=address of terminating zero in string
add x1, x1, #-1    //x1-- to go to lowest digit

digits_start:

udiv x5, x0, x2        // x5 = x0 / x2 (quotient)
msub x6, x5, x2, x0    // x6 = x0-(x5*x2)  (remainder)
mov x0, x5             //copy the quotient back to x0
//x6 is now remainder and transformed into the character digits_start

cmp x6, #10 //compare remainder to ten
b.lt decimal_digit
b.ge hexadecimal_digit

decimal_digit:   #we go here if it is only a digit 0 to 9

add x6, x6, #0x30

b save_digit

hexadecimal_digit:
add x6, x6, -10
add x6, x6, 0x41

save_digit:

strb w6, [x1] //store low byte of x6 to address x1
cmp x0, #0    //compare x0 to 0
b.eq intstr_end
add x1, x1, #-1 //move to next digit index
add x3, x3, #1  //add 1 to the int width
b digits_start

intstr_end:

mov x6, #0x30 //ASCII '0' character
prefix_zeros:
cmp x3, x4     //have we met the minimum digits?
b.ge end_zeros //if so, stop prefixing the zeros
add x1, x1, #-1 //move to next digit index
strb w6, [x1] //store low byte of x6 to address x1
add x3, x3, #1  //add 1 to the int width
b prefix_zeros
end_zeros:

//now move string address from x1 to x0 
//this is so that we can call putstr next
mov x0, x1

ret





putint:

add sp, sp, #-16

str lr, [sp]        //store lr at address of sp
str x0, [sp,8]      //store x0 at address of sp+8

bl intstr
bl putstr

ldr lr, [sp]        //load lr from address of sp
ldr x0, [sp,#8]     //load x0 from address of sp+8
add sp, sp, #16

ret

// the putline function prints a newline to standard output

putline:
add sp,sp, #-16    //subtract 16 from stack pointer
str lr, [sp]       //store lr at address of sp
str x0, [sp,8]     //store x0 at address of sp+8
ldr x0, =line
bl putstr
ldr lr, [sp]       //load lr from address of sp
ldr x0, [sp,#8]    //load x0 from address of sp+8
add sp,sp, #16     //add 16 to stack pointer
ret

// the putchar function prints a char from low byte of x0 to standard output

putchar:
add sp,sp, #-24
str lr, [sp]       //store lr at address of sp
str x0, [sp,#8]     //store x0 at address of sp+8
str x1, [sp,#16]    //store x0 at address of sp+8
ldr x1, =char      //load char address to x1
strb w0, [x1]      //store low byte of x0 at this temp address
mov x0, x1         //mov char address to x0
bl putstr
ldr lr, [sp]       //load lr from address of sp
ldr x0, [sp,#8]    //load x0 from address of sp+8
ldr x1, [sp,#16]    //load x0 from address of sp+8
add sp,sp, #24
ret

// the putspace function prints a space to standard output

putspace:
add sp,sp, #-16    //subtract 16 from stack pointer
str lr, [sp]       //store lr at address of sp
str x0, [sp,8]     //store x0 at address of sp+8
ldr x0, =space
bl putstr
ldr lr, [sp]       //load lr from address of sp
ldr x0, [sp,#8]    //load x0 from address of sp+8
add sp,sp, #16     //add 16 to stack pointer
ret


.section .rodata

string0: .asciz "Hello, World of ARM Assembly!\n"
string1: .asciz "The putstr and putint functions are written!\n"

//These variables are for outputting special strings
//such as a newline, space, or a single character based on s0

space: .byte 0x20, 0
line:  .byte 0x0A, 0

.section .bss
.align 16
.space 0x4000               // Reserve 16 KB for stack
stack_top:
