global  _start

section .data ; Data used by the program goes in the data section

string0 db 'chastelib test suite for Intel 64-bit Assembly on Linux',0Ah,0
input_string_int db '100',0

; This is the location in memory where digits are written to by the intstr function
; The string of bytes and settings such as the radix and width are global variables defined below.

int_string db 64 dup '?' ;enough bytes to hold maximum size 64-bit binary integer
int_string_end db 0 ;zero byte terminator for the integer string

radix dq 2 ;radix or base for integer output. 2=binary, 8=octal, 10=decimal, 16=hexadecimal
int_width dq 8

strint_error db 0 ;declare a byte variable that keeps track of errors

;the address below is where the putchar function temporarily stores the byte in the al register
;before it calls putstring to print it because it is literally a 1 byte long string
;because it is written to, it place here in the data section

char: db 0,0

;These are predefined strings for a space or newline
; because these are common things I need to print.

space db ' ',0
line db 0Ah,0

section .text ;The executable code goes in the text section.

_start: ;The linker expects this label to exist and to begin running here.

mov rax,string0
call putstring

mov qword[radix],16       ;I can choose the radix for integer output!
mov qword[int_width],1    ;and the width of each integer for padded zeros

mov rax,input_string_int  ;address of input string to convert to integer
call strint               ;call strint to return the string in rax register
mov rbx,rax               ;rbx=rax (copy the converted value returned in rax to rbx)

mov rax,0
loop0:

mov qword[radix],2        ;set radix to binary
mov qword[int_width],8    ;width of 8 bits
call putint
call putspace
mov qword[radix],16       ;set radix to hexadecimal
mov qword[int_width],2    ;width of 2 hex digits
call putint
call putspace
mov qword[radix],10       ;set radix to decimal (what humans read)
mov qword[int_width],3    ;width of 3 decimal digits
call putint

cmp al,0x20               ;check if al is in printable range
jb not_char               ;if not then jump to not_char label
cmp al,0x7E
ja not_char

call putspace
call putchar              ;print the character if it is in the range 0x20 to 0x7E

not_char:                 ;jump here if character is outside range to print

call putline              ;print newline before the next loop

inc rax
cmp rax,rbx;
jnz loop0

mov rax,string0
call putstring

mov rax,0x3C              ;exit (kernel opcode 0x3C on 64 bit systems) (60 decimal)
mov rdi,0                 ;return 0 status on exit - 'No Errors'
syscall                   ;system call for 64-bit Linux kernel

putstring:

push rax
push rbx
push rcx
push rdx
push rdi
push rsi

mov rdi,rax             ;copy eax to rdi to be used as index to the string

putstring_strlen_start: ;this loop finds the length of the string as part of the putstring function

cmp [rdi],byte 0        ;compare byte at address rdi with 0
jz putstring_strlen_end ;if comparison was zero, jump to loop end because we have found the length
inc rdi
jmp putstring_strlen_start

putstring_strlen_end:
sub rdi,rax ;subtract start pointer from current pointer to get length of string

;Write string using Linux Write system call.
;Reference for 64 bit x86 syscalls is below.
;https://www.chromium.org/chromium-os/developer-library/reference/linux-constants/syscalls/#x86_64-64-bit

mov rdx,rdi      ;number of bytes to write
mov rsi,rax      ;pointer/address of string to write
mov rdi,1        ;write to the STDOUT file
mov rax,1        ;write (kernel opcode 1 on 64 bit systems)
syscall          ;system call for 64-bit Linux kernel

pop rsi
pop rdi
pop rdx
pop rcx
pop rbx
pop rax

ret ;this is the end of the putstring function return to calling location

;this function creates a string of the integer in rax
;it uses the global radix variable to determine base
;from 2 to 36 and then loads rax with the string address
;so it is ready be used with the putstring function

intstr:

mov rbx,int_string_end-1 ;find address of lowest digit
mov rcx,1

digits_start:

mov rdx,0;
div qword [radix]
cmp rdx,10
jb decimal_digit
jnb hexadecimal_digit

decimal_digit: ;we go here if it is only a digit 0 to 9
add rdx,'0'
jmp save_digit

hexadecimal_digit:
sub rdx,10
add rdx,'A'

save_digit:

mov [rbx],dl
cmp rax,0
jz intstr_end
dec rbx
inc rcx
jmp digits_start

intstr_end:

prefix_zeros:
cmp rcx,[int_width]
jnb end_zeros
dec rbx
mov [rbx],byte '0'
inc rcx
jmp prefix_zeros
end_zeros:

mov rax,rbx ;point eax register to this string for putstring

ret

;function to print string form of whatever integer is in rax
;The radix determines which number base the string form takes.
;Anything from 2 to 36 is a valid radix
;in practice though, only bases 2,8,10,and 16 will make sense to other programmers
;this function does not process anything by itself but calls the combination of my other
;functions in the order I intended them to be used.

putint: 

push rax
push rbx
push rcx
push rdx

call intstr
call putstring

pop rdx
pop rcx
pop rbx
pop rax

ret

;this function converts a string pointed to by rax into an integer returned in rax instead
;it is a little complicated because it has to account for whether the character in
;a string is a decimal digit 0 to 9, or an alphabet character for bases higher than ten
;it also checks for both uppercase and lowercase letters for bases 11 to 36
;finally, it checks if that letter makes sense for the base.
;For example, G to Z cannot be used in hexadecimal, only A to F can
;The purpose of writing this function was to be able to accept user input as integers
;This function is improved with error checking and uses the new strint_error variable
;The program can check this value after the call and see how many errors happened.

strint:

mov rbx,rax ;copy string address from rax to rbx because rax will be replaced soon!
mov rax,0
mov byte[strint_error],0 ;set errors to 0 at the start of this function

read_strint:
mov rcx,0   ;zero rcx so only lower 8 bits are used
mov cl,[rbx]
inc rbx
cmp cl,0    ;compare this byte with 0
jz strint_end ; if comparison was zero, this is the end of string

;if char is below '0' or above '9', it is outside the range of these and is not a digit
cmp cl,'0'
jb not_digit
cmp cl,'9'
ja not_digit

;but if it is a digit, then correct and process the character
is_digit:
sub cl,'0'
jmp process_char

not_digit:
;it isn't a decimal digit, but it could be perhaps an alphabet character
;which could be a digit in a higher base like hexadecimal
;we will check for that possibility next

;if char is below 'A' or above 'Z', it is outside the range of these and is not capital letter
cmp cl,'A'
jb not_upper
cmp cl,'Z'
ja not_upper

is_upper:
sub cl,'A'
add cl,10
jmp process_char

not_upper:

;if char is below 'a' or above 'z', it is outside the range of these and is not lowercase letter
cmp cl,'a'
jb not_lower
cmp cl,'z'
ja not_lower

is_lower:
sub cl,'a'
add cl,10
jmp process_char

not_lower:

;if we have reached this point, result invalid and end function with error
jmp strint_end_error

process_char:

cmp rcx,[radix] ;compare char with radix
jnb strint_end_error ;if this value is above or equal to radix, it is too high despite being a valid digit/alpha

mov rdx,0 ;zero rdx because it is used in mul sometimes
mul qword [radix] ;mul rax with radix
add rax,rcx

jmp read_strint ;jump back and continue the loop if nothing has exited it

strint_end_error:  ;we jump here if there was an error with one of the chars
inc byte[strint_error] ;increment error counter because char invalid

strint_end: ;we jump here when no errors happened

ret

;The utility functions below simply print a space or a newline.
;these help me save code when printing lots of strings and integers.

putspace:
push rax
mov rax,space
call putstring
pop rax
ret

putline:
push rax
mov rax,line
call putstring
pop rax
ret

;a function for printing a single character that is the value of al

putchar:
push rax
mov [char],al
mov rax,char
call putstring
pop rax
ret

;a small function just for the common operation
;printing an integer followed by a space
;this saves a few bytes in the assembled code
;by reducing the number of function calls in the main program

putint_and_space:
call putint
call putspace
ret

;a small function just for the common operation
;printing an integer followed by a line feed
;this saves a few bytes in the assembled code
;by reducing the number of function calls in the main program

putint_and_line:
call putint
call putline
ret

;a small function just for the common operation
;printing a string followed by a line feed
;this saves a few bytes in the assembled code
;by reducing the number of function calls in the main program
;it also means we don't need to include a newline in every string!

putstr_and_line:
call putstring
call putline
ret

; This Assembly source file has been formatted for the NASM assembler.
; The is the 64-bit code version of the program.
; The following 3 commands assemble, link, and run the program
;
;main-nasm:
;	nasm -f elf64 main.asm
;	ld -m elf_x86_64 main.o -o main
;	./main
