; Registers used: 
;
; rax	Accumulator		Holds the number being divided.		Required: div only works on rax.
; rbx	Base			The current Fibonacci number.		Free choice: any spare register works.
; rcx	Counter			Loop counter, then the divisor.		Convention: counters usually go in rcx.
; rdx	Data			The remainder from div.				Required: div always puts the remainder in rdx.
; rdi	Dest. index		Ptr to where next digit is written. Convention: "destination" fits the job.
; rsi	Source index	Start of the text to print.			Required for the syscall.

default rel                     ; addresses like [buffer] are relative to the instruction pointer

SECTION .bss                    ; uninitialized memory, reserved when the program starts
buffer  resb    12              ; 12 bytes for the input text
output  resb    21              ; 20 digits (max for a 64-bit number) + 1 newline

SECTION .text                   ; the code itself
global  _start                  ; entry point, like main()

_start:
    ; Read input
    mov     rax, 0              ; sys_read
    mov     rdi, 0              ; stdin
    lea     rsi, [buffer]       ; where to put the bytes (lea = load the address, not the value)
    mov     rdx, 12             ; max number of bytes to read
    syscall                     ; ask the kernel to do it

    ; Convert ASCII digit to integer (COUNT)
    movzx   rcx, byte [buffer]  ; load the first character, padding the rest of rcx with zeros
    sub     rcx, '0'            ; '7' is 55 in ASCII, '0' is 48, so 55 - 48 = 7

	; Check if input is 0
    xor     rax, rax            ; result = 0 if invalid (xor with itself = 0)
    cmp     rcx, 0              ; N == 0?
    je      .format             ; if so, skip straight to printing

	; Load registers with F(0) and F(1)
    mov     rax, 0              ; rax = previous Fibonacci number, F(0) = 0
    mov     rbx, 1              ; rbx = current Fibonacci number, F(1) = 1
    dec     rcx                 ; we already have F(1), so one less step to go
    jz      .format             ; N was 1: answer is already in rbx

.loop:
	; Fib counting loop
    add     rax, rbx            ; rax = previous + current = next
    xchg    rax, rbx            ; swap: rbx = next (new current), rax = old current (new previous)
    dec     rcx                 ; one step done
    jnz     .loop               ; repeat until the counter hits 0

.format:
	; Prepare output
    mov     rax, rbx            ; number to convert
    mov     rcx, 10             ; divisor
    lea     rdi, [output + 20]  ; point rdi at the last byte of the output address
    mov     byte [rdi], 10      ; set newline at rdi (10 = '\n')

.digit_loop:
	; Add each digit to output
    xor     rdx, rdx            ; high half of acc before div
    div     rcx                 ; rax = tens, rdx = ones
    add     dl, '0'             ; turn remainder into ascii
    dec     rdi                 ; move active address one byte to the left
    mov     [rdi], dl           ; store digit
    test    rax, rax            ; check if quotient is 0
    jnz     .digit_loop         ; loop again if quotient != 0

.print:
	; Print output
    mov     rsi, rdi            ; start of the text = the last digit we wrote
    lea     rdx, [output + 21]  ; one past the newline
    sub     rdx, rsi            ; length = end - start
    mov     rax, 1              ; sys_write
    mov     rdi, 1              ; stdout
    syscall

.done:
	; Exit
    mov     rax, 60             ; sys_exit
    mov     rdi, 0              ; exit code 0 = success
    syscall
