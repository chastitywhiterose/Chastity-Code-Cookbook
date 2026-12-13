runarm64:
	aarch64-linux-gnu-as start.s -o start.o
	aarch64-linux-gnu-ld -Ttext=0x40000000 start.o -o kernel.elf
	qemu-system-aarch64 -M virt -cpu cortex-a57 -nographic -kernel kernel.elf
disasm:
	aarch64-linux-gnu-objdump -d kernel.elf 
