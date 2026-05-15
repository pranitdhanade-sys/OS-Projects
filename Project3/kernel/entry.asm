[BITS 32]

section .text
global _start
extern kernel_main

_start:
    cli

    mov esp, stack_top

    call kernel_main

halt:
    hlt
    jmp halt

section .bss
align 16
stack_bottom:
    resb 8192
stack_top:

section .note.GNU-stack noalloc noexec nowrite progbits
