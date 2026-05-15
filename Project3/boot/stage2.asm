[BITS 16]
[ORG 0x8000]

; Stage 2 starts as executable code. Keep data (like the GDT) after the
; initial jump so the CPU does not try to execute descriptor bytes.
jmp start_stage2

; ==========================================
; Constants shared with the disk layout in the Makefile
; ==========================================

CODE_SEG equ 0x08
DATA_SEG equ 0x10

KERNEL_SECTORS  equ 12
KERNEL_START_SECTOR equ 6      ; LBA 5 on a 1.44MB floppy is CHS sector 6
KERNEL_LOAD_SEG equ 0x1000     ; physical address 0x10000
KERNEL_LOAD_OFF equ 0x0000
KERNEL_LOAD_ADDR equ 0x10000

; ==========================================
; GDT definitions
; ==========================================

gdt_start:
    dq 0x0000000000000000 ; null descriptor
    dq 0x00CF9A000000FFFF ; 32-bit code segment
    dq 0x00CF92000000FFFF ; 32-bit data segment
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

BOOT_DRIVE db 0

; ==========================================
; 16-bit real-mode entry
; ==========================================

start_stage2:
    cli
    mov [BOOT_DRIVE], dl

    xor ax, ax
    mov ds, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov si, msg_stage2
    call print_string

    call enable_a20
    call load_kernel

    cli
    lgdt [gdt_descriptor]

    ; Enter protected mode.
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:init_pm

; ==========================================
; Enable the A20 line through the fast A20 gate
; ==========================================

enable_a20:
    in al, 0x92
    or al, 2
    out 0x92, al
    ret

; ==========================================
; Load the flat kernel image from disk into memory
; ==========================================

load_kernel:
    pusha

    mov ax, KERNEL_LOAD_SEG
    mov es, ax
    xor bx, bx

    mov ah, 0x02
    mov al, KERNEL_SECTORS
    mov ch, 0
    mov cl, KERNEL_START_SECTOR
    mov dh, 0
    mov dl, [BOOT_DRIVE]

    int 0x13
    jc disk_error

    mov si, kernel_loaded_msg
    call print_string

    popa
    ret

disk_error:
    mov si, disk_msg
    call print_string
    jmp $

; ==========================================
; 16-bit BIOS print
; ==========================================

print_string:
    lodsb
    or al, al
    jz done16
    mov ah, 0x0E
    int 0x10
    jmp print_string

done16:
    ret

; ==========================================
; 32-bit Protected Mode
; ==========================================

[BITS 32]

init_pm:
    mov ax, DATA_SEG
    mov ds, ax
    mov ss, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov esp, 0x90000

    mov esi, protected_msg
    call print_string_pm

    jmp KERNEL_LOAD_ADDR

; ==========================================
; 32-bit VGA print
; ==========================================

print_string_pm:
    mov edx, 0xB8000

next_char:
    lodsb
    or al, al
    jz done32

    mov [edx], al
    inc edx

    mov byte [edx], 0x07
    inc edx

    jmp next_char

done32:
    ret

msg_stage2 db "Stage2 Loaded...",0
kernel_loaded_msg db "Kernel Loaded...",0
protected_msg db "Protected Mode Active",0
disk_msg db "Disk Read Error!",0

; Stage 1 loads exactly four sectors for Stage 2.
times (512 * 4)-($-$$) db 0
