ENTRY(_start)

MEMORY {
    RAM (rwx) : ORIGIN = 0x40100000, LENGTH = 128M
}

SECTIONS {
    .text : {
        KEEP(*(.text.boot))
        *(.text*)
    } > RAM

    .rodata : { *(.rodata*) } > RAM
    .data   : { *(.data*) } > RAM
    .bss    : { *(.bss* COMMON) } > RAM

    . = ALIGN(16);
    . += 0x4000; /* 16 KB stack */
    _estack = .;
}
