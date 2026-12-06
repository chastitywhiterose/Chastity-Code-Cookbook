runarm64:
	aarch64-linux-gnu-gcc -ffreestanding -nostdlib -fno-pie -no-pie -O2 -T linker.ld start.s main.c -o kernel.elf
#	echo booting QEMU: press Ctrl+A then X to escape emulator
	qemu-system-aarch64 -M virt -cpu cortex-a57 -nographic -semihosting -kernel kernel.elf
