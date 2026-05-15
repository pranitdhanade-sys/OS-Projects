[BITS 32]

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
resb 8192
stack_top: