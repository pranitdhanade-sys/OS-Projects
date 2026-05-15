; ==========================================
; memory.asm
; BIOS Memory Detection
; ==========================================

[BITS 16]

MEMORY_MAP_ADDR equ 0x5000

detect_memory:

    pusha

    xor ebx, ebx
    mov di, MEMORY_MAP_ADDR

.next_entry:

    mov eax, 0xE820
    mov edx, 0x534D4150     ; "SMAP"
    mov ecx, 24

    int 0x15
    jc .done

    add di, 24

    cmp ebx, 0
    jne .next_entry

.done:
    popa
    ret