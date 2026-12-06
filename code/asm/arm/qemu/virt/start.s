.section ".text.boot"
.global _start

_start:
    // Set stack pointer to top of stack defined in linker.ld
    ldr x0, =_estack
    mov sp, x0

    // Jump to C entry point
    bl main

hang:
    wfe
    b hang
