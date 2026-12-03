default rel

SECTION .bss
buffer  resb    12
output  resb    21

SECTION .text
global  _start

_start:
    ; Read input
    mov     rax, 0          ; sys_read
    mov     rdi, 0          ; stdin
    lea     rsi, [buffer]
    mov     rdx, 12
    syscall

    ; Convert ASCII digit to integer (COUNT)
    movzx   rcx, byte [buffer]
    sub     rcx, '0'

    xor     rax, rax        ; result = 0 if invalid
    cmp     rcx, 0
    je      .format
    
    mov     rax, 0
    mov     rbx, 1
    dec     rcx
    jz      .format

.loop:
    add     rax, rbx
    xchg    rax, rbx
    dec     rcx
    jnz     .loop

.format:
    mov     rax, rbx            ; number to convert
    mov     rcx, 10             ; divisor
    lea     rdi, [output + 20]  ; point rdi at the last byte of the output adress
    mov     byte [rdi], 10      ; set newline at rdi
    
.digit_loop:
    xor     rdx, rdx            ; high half of acc before div
    div     rcx                 ; rax = tens, rdx = ones
    add     dl, '0'             ; turn remainder into ascii
    dec     rdi                 ; move active address one byte to the left
    mov     [rdi], dl           ; store digit
    test    rax, rax            ; check if quotient is 0
    jnz     .digit_loop         ; loop again if quotient != 0

.print:
    mov     rsi, rdi
    lea     rdx, [output + 21]
    sub     rdx, rsi
    mov     rax, 1          ; sys_write
    mov     rdi, 1          ; stdout
    syscall

.done:
    mov     rax, 60         ; sys_exit
    mov     rdi, 0
    syscall