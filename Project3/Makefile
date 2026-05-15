# ==========================================
# OS Project Makefile
# ==========================================

BUILD_DIR=build

ASM=nasm
CC=gcc
LD=ld
OBJCOPY=objcopy

CFLAGS=-ffreestanding -m32 -fno-pic -fno-pie -fno-stack-protector -nostdlib -nostartfiles -nodefaultlibs
LDFLAGS=-m elf_i386 -T kernel/linker.ld -nostdlib

STAGE2_SECTORS=4
KERNEL_SECTORS=12

all: directories os-image

# ==========================================
# Create Build Directory
# ==========================================

directories:
	mkdir -p $(BUILD_DIR)

# ==========================================
# Stage 1
# ==========================================

$(BUILD_DIR)/stage1.bin: boot/stage1.asm | directories
	$(ASM) -f bin boot/stage1.asm \
	-o $(BUILD_DIR)/stage1.bin

# ==========================================
# Stage 2
# ==========================================

$(BUILD_DIR)/stage2.bin: boot/stage2.asm | directories
	$(ASM) -f bin boot/stage2.asm \
	-o $(BUILD_DIR)/stage2.bin
	@test $$(stat -c%s $(BUILD_DIR)/stage2.bin) -eq $$((512 * $(STAGE2_SECTORS))) || \
	(echo "stage2.bin must be exactly $(STAGE2_SECTORS) sectors"; exit 1)

# ==========================================
# Kernel Entry
# ==========================================

$(BUILD_DIR)/entry.o: kernel/entry.asm | directories
	$(ASM) -f elf32 kernel/entry.asm \
	-o $(BUILD_DIR)/entry.o

# ==========================================
# Kernel C
# ==========================================

$(BUILD_DIR)/kernel.o: kernel/kernel.c | directories
	$(CC) $(CFLAGS) \
	-c kernel/kernel.c \
	-o $(BUILD_DIR)/kernel.o

# ==========================================
# Link Kernel ELF
# ==========================================

$(BUILD_DIR)/kernel.elf: \
$(BUILD_DIR)/entry.o \
$(BUILD_DIR)/kernel.o

	$(LD) $(LDFLAGS) \
	-o $(BUILD_DIR)/kernel.elf \
	$(BUILD_DIR)/entry.o \
	$(BUILD_DIR)/kernel.o

# ==========================================
# Convert ELF -> Flat Binary
# ==========================================

$(BUILD_DIR)/kernel.bin: \
$(BUILD_DIR)/kernel.elf

	$(OBJCOPY) \
	-O binary \
	$(BUILD_DIR)/kernel.elf \
	$(BUILD_DIR)/kernel.bin
	@test $$(stat -c%s $(BUILD_DIR)/kernel.bin) -le $$((512 * $(KERNEL_SECTORS))) || \
	(echo "kernel.bin must fit in $(KERNEL_SECTORS) sectors"; exit 1)

# ==========================================
# Create Disk Image
# ==========================================

os-image: \
$(BUILD_DIR)/stage1.bin \
$(BUILD_DIR)/stage2.bin \
$(BUILD_DIR)/kernel.bin

	dd if=/dev/zero \
	of=os.img \
	bs=512 \
	count=2880

	dd if=$(BUILD_DIR)/stage1.bin \
	of=os.img \
	conv=notrunc

	dd if=$(BUILD_DIR)/stage2.bin \
	of=os.img \
	bs=512 \
	seek=1 \
	conv=notrunc

	dd if=$(BUILD_DIR)/kernel.bin \
	of=os.img \
	bs=512 \
	seek=5 \
	conv=notrunc

# ==========================================
# Run QEMU
# ==========================================

run: all
	qemu-system-i386 \
	-drive format=raw,file=os.img \
	-serial stdio \
	-no-reboot \
	-snapshot

# ==========================================
# Debug Mode
# ==========================================

debug: all
	qemu-system-i386 \
	-drive format=raw,file=os.img \
	-s \
	-S

# ==========================================
# Clean
# ==========================================

clean:
	rm -rf $(BUILD_DIR)
	rm -f os.img
