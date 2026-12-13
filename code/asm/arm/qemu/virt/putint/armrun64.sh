#!/bin/sh
aarch64-linux-gnu-as main.s -o main.o
aarch64-linux-gnu-ld -Ttext=0x40000000 main.o -o kernel.elf
qemu-system-aarch64 -M virt -cpu cortex-a57 -nographic -kernel kernel.elf