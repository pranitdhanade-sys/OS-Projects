build:
	nasm -f bin boot.asm -o boot.bin
	dd if=/dev/zero of=os.img bs=512 count=2880
	dd if=boot.bin of=os.img conv=notrunc

run:
	qemu-system-x86_64 -drive format=raw,file=os.img -net none -snapshot

#make build
#make run