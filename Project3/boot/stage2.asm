[BITS 16]
[ORG 0x8000]

; GDT definitions
CODE_SEG equ 0x08
DATA_SEG equ 0x10

gdt_start:
    dq 0x0000000000000000 ; null descriptor
    dq 0x00CF9A000000FFFF ; code segment
    dq 0x00CF92000000FFFF ; data segment
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

enable_a20:
    ; Code to enable A20 line
    in al, 0x92
    or al, 2
    out 0x92, al
    ret

start_stage2:

    cli

    mov si, msg_stage2
    call print_string

    call enable_a20

    lgdt [gdt_descriptor]

    ; Enter protected mode
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:init_pm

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

    jmp $

; ==========================================
; 16-bit print
; ==========================================

[BITS 16]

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
; 32-bit VGA print
; ==========================================

[BITS 32]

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
protected_msg db "Protected Mode Active",0