; ==========================================
; disk.asm
; BIOS Disk Routines
; ==========================================

[BITS 16]

disk_load:

    pusha

    ; Inputs:
    ; AX = number of sectors
    ; CX = starting sector
    ; DX = drive number
    ; ES:BX = destination buffer

    mov ah, 0x02
    mov al, byte ax

    mov ch, 0x00      ; cylinder
    mov dh, 0x00      ; head
    ; CL already contains sector

    int 0x13
    jc disk_error

    popa
    ret

disk_error:

    mov si, disk_error_msg
    call print_string

    jmp $

disk_error_msg db "Disk Read Failure!",0