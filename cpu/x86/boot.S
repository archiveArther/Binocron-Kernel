.set MB_MAGIC,  0x1BADB002
.set MB_FLAGS,  0x00000003
.set MB_CHECK,  -(MB_MAGIC + MB_FLAGS)

.section .multiboot, "a"
.align 4
.long MB_MAGIC
.long MB_FLAGS
.long MB_CHECK

.section .bss, "aw", @nobits
.align 16
stack_bottom:
    .skip 32768
stack_top:

.section .text
.globl _start
_start:
    cli
    mov $stack_top, %esp
    call kernel_main
1:  cli
    hlt
    jmp 1b
