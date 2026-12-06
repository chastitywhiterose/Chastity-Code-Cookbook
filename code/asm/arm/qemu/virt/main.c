#include <stdint.h>

#define UART0_BASE 0x09000000UL
#define UART0_DR   (*(volatile uint32_t *)(UART0_BASE + 0x00))
#define UART0_FR   (*(volatile uint32_t *)(UART0_BASE + 0x18))
#define UART_FR_TXFF (1 << 5) // Transmit FIFO full bit

void uart_putc(char c) {
    while (UART0_FR & UART_FR_TXFF) { }
    UART0_DR = (uint32_t)c;
}

void uart_puts(const char *s) {
    while (*s) {
        if (*s == '\n') uart_putc('\r');
        uart_putc(*s++);
    }
}

void main(void) {
    uart_puts("Hello from AArch64 QEMU virt!\n");
    while (1) { }
}
