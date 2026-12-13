.section ".text.boot"
.global _start

_start:
    ldr x0, =_estack
    mov sp, x0

    bl main

    mov x0, #0
    bl qemu_exit_code

hang:
    wfe
    b hang

// void qemu_exit_code(uint64_t status) -> status passed in x0
qemu_exit_code:
    movz x2, #0x0026
    movk x2, #0x0002, lsl #16   // x2 = 0x20026 (ADP_Stopped_ApplicationExit)
    stp x2, x0, [sp, #-16]!     // Push {0x20026, status} onto 16-byte aligned stack
    mov x1, sp                  // x1 = pointer to parameter block
    mov w0, #0x20               // w0 = SYS_EXIT_EXTENDED
    hlt #0xf000
    add sp, sp, #16
    ret
