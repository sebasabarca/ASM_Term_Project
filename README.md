# Fibonacci in x86-64 Assembly

A small x86-64 Linux program in NASM assembly. It reads a single digit `n`
from standard input and prints the n-th Fibonacci number to standard output.

## Collaborators

- **Sebastian Abarca**
- **Bill Hodges**
- **Juke Surry**

## Run it online

This program was written and tested using an online assembly playground called
[x86-64 playground](https://app.x64.halb.it), a free assembly editor and debugger that
runs in any browser.

1. Open <https://app.x64.halb.it>.
2. Select **NASM** as the assembler.
3. Replace the editor default code with the code from `fib.asm`.
4. Click on run and when it asks for input, type a digit (for example `7`) and
   press Enter. It then prints the result.
5. To see the step by step, use the debugger to move through the program one instruction.

## Example output

| Input | Output |
| ----- | ------ |
| 0     | 0      |
| 1     | 1      |
| 2     | 1      |
| 5     | 5      |
| 7     | 13     |
| 9     | 34     |

## How it works

1. **Read input**: `sys_read` reads up to 12 bytes from stdin into `buffer`.
2. **Convert**: Only the first digit read from the buffer its used.
3. **Compute**: `rax` and `rbx` hold two consecutive Fibonacci sequence numbers. Each iteration of the
   loop adds them and swaps them to compute the next one. `rbx` always holds the last value computed.
4. **Format**: the result then gets divided by 10 repeatedly. The remainder is one digit that gets
   converted to ASCII and written right to left into `output`.
5. **Print**: `sys_write` prints the result.
6. **Exit**: `sys_exit` ends the program with status 0.

## Limitations

- Only the **first character** of the input is read, so valid inputs are digits `0`–`9`.
  Entering `12` would compute F(1).
- There is **no input validation**. A letter is treated as a larger number and an empty line makes the loop run forever.
