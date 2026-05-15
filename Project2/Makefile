build:
	nasm -f elf32 boot.asm -o boot.o
	gcc -m32 -ffreestanding -c kernel.c -o kernel.o
	ld -m elf_i386 -T linker.ld -o kernel.bin boot.o kernel.o

	mkdir -p iso/boot/grub
	cp kernel.bin iso/boot/
	cp grub.cfg iso/boot/grub/

	grub-mkrescue -o tinyos.iso iso

run:
	qemu-system-i386 \
	-cdrom tinyos.iso \
	-net none \
	-snapshot