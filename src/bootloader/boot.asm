[org 0x7c00]
[bits 16]
; offsets
CODE_OFFSET equ 0x8
DATA_OFFSET equ 0x10

KERNEL_START_ADDR equ 0x100000

start:
    cli
    mov ax, 0x00
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00
    sti

    ; load kernel

    mov bx, 0x8000
    mov dh, 0x00
    mov dl, 0x80
    mov cl, 0x02
    mov ch, 0x00
    mov ah, 0x02
    mov al, 8
    int 0x13

jc disc_read_error

load_protected_mode:
    cli
    lgdt[gdt_decriptor]
    mov eax, cr0
    or al , 1
    mov cr0, eax
    jmp CODE_OFFSET:Protected_Mode

disc_read_error:
    hlt
; GDT
gdt_start:
    dd 0x0
    dd 0x0
    ; Code segment desciptor
    dw 0xFFFF ; Limit
    dw 0x0000 ; Base 1
    db 0x00 ; Base 2
    db 10011010b ; Access byte
    db 11001111b ; Flags byte
    db 0x00 ; Base

    ; Data segment desciptor
    dw 0xFFFF ; Limit
    dw 0x0000 ; Base 1
    db 0x00 ; Base 2
    db 10010010b ; Access byte 10010010b
    db 11001111b ; Flags byte
    db 0x00 ; Base

gdt_end:

gdt_decriptor:
    dw gdt_end - gdt_start - 1 ; Size
    dd gdt_start


[BITS 32]
Protected_Mode:
    mov ax, DATA_OFFSET
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov ebp, 0x9c00
    mov esp, ebp


    in al, 0x92
    or al, 2
    out 0x92, al

    mov esi, 0x8000
    mov edi, KERNEL_START_ADDR
    mov ecx, (512 * 8) / 4
    rep movsd

    jmp CODE_OFFSET:KERNEL_START_ADDR


times 510 - ($ - $$) db 0
dw 0xAA55