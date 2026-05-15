; ==========================================
; Stage 1 Bootloader
; Loads Stage 2 from disk
; ==========================================

[BITS 16]
[ORG 0x7C00]

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    sti

    mov [BOOT_DRIVE], dl

    mov si, boot_msg
    call print_string

    ; Read Stage2 from disk
    mov ah, 0x02        ; BIOS read sector
    mov al, 4           ; number of sectors
    mov ch, 0           ; cylinder
    mov cl, 2           ; sector
    mov dh, 0           ; head
    mov dl, [BOOT_DRIVE]

    mov bx, 0x8000      ; load address

    int 0x13
    jc disk_error

    mov dl, [BOOT_DRIVE]
    jmp 0x0000:0x8000

disk_error:
    mov si, disk_msg
    call print_string
    jmp $

; ==========================================
; Print routine
; ==========================================

print_string:
    lodsb
    or al, al
    jz done
    mov ah, 0x0E
    int 0x10
    jmp print_string

done:
    ret

boot_msg db "Stage1 Bootloader...",0
disk_msg db "Disk Read Error!",0

BOOT_DRIVE db 0

times 510-($-$$) db 0
dw 0xAA55