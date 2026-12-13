aarch64-linux-gnu-gcc -ffreestanding -nostdlib -fno-pie -no-pie -O2 -T linker.ld start.s main.c -o kernel.elf
qemu-system-aarch64 -M virt -cpu cortex-a57 -nographic -semihosting -kernel kernel.elf
