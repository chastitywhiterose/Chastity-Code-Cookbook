.model tiny

.code

org 100h

main:

mov ax, offset string0
call putstring

mov word ptr[radix],16           ; can choose radix for integer output!
mov word ptr[int_width],1

mov ax, offset input_string_int  ;address of input string to convert to integer using current radix
call strint              ;call strint to return the string in eax register
mov bx,ax                ;bx=ax (copy the converted value returned in ax to bx)

mov ax,0
loop1:

mov word ptr[radix],2            ;set radix to binary
mov word ptr[int_width],8        ;width of 8 bits
call putint
call putspace
mov word ptr[radix],16           ;set radix to hexadecimal
mov word ptr[int_width],2        ;width of 2 hex digits
call putint
call putspace
mov word ptr[radix],10           ;set radix to decimal (what humans read)
mov word ptr[int_width],3        ;width of 3 decimal digits
call putint

cmp al,0x20 ;check if al is in printable range
jb not_char ;if not then jump to not_char label
cmp al,0x7E 
ja not_char

call putspace
call putchar ;print the character if it is in the range 0x20 to 0x7E

not_char:    ;jump here if character is outside range to print

call putline ;print newline before the next loop

inc ax
cmp ax,bx;
jnz loop1

mov ax,4C00h ;DOS system call number ah=0x4C to exit program with ah=0x00 as return value
int 21h      ;DOS interrupt to exit the program with numbers on previous line

putstring:

push ax
push bx
push cx
push dx

mov bx,ax                  ;copy ax to bx to be used as index to the string

putstring_strlen_start:    ;this loop finds the length of the string as part of the putstring function

cmp byte ptr[bx], 0             ;compare this byte with 0
jz putstring_strlen_end    ;if comparison was zero, jump to loop end because we have found the length
inc bx
jmp putstring_strlen_start ;jump to the start of the loop and keep trying until we find a zero

putstring_strlen_end:
sub bx,ax                  ; sub ax from bx to get the difference for number of bytes

;Write string using DOS Write system call.
;write(int fd, const void buf[.count], size_t count);
;ax=0x40,bx=fd,dx=buf,cx=count

mov cx,bx        ;number of bytes to write
mov dx,ax        ;pointer/address of string to write
mov bx,1         ;write to the STDOUT file
mov ah,0x40      ;write (kernel opcode 0x40 on 16 bit DOS)
int 21h          ;system call for 16-bit DOS kernel

pop dx
pop cx
pop bx
pop ax

ret ;this is the end of the putstring function return to calling location

; This is the location in memory where digits are written to by the intstr function
; The string of bytes and settings such as the radix and width are global variables defined below.

int_string db 16 dup '?' ;reserve bytes for characters string for 16-bit binary integer

int_string_end db 0 ;zero byte terminator for the integer string

radix dw 2     ;radix or base for integer output. 2=binary, 8=octal, 10=decimal, 16=hexadecimal
int_width dw 8 ;default width of integers. Extra zeros prefixed if more than 1

;this function creates a string of the integer in ax
;it uses the above radix variable to determine base from 2 to 36
;it then loads ax with the address of the string
;this means that it can be used with the putstring function

intstr:

mov bx, offset int_string_end-1 ;find address of lowest digit(just before the newline 0Ah)
mov cx,1

digits_start:

mov dx,0;
div word ptr[radix]
cmp dx,10
jb decimal_digit
jnb hexadecimal_digit

decimal_digit: ;we go here if it is only a digit 0 to 9
add dx,'0'
jmp save_digit

hexadecimal_digit:
sub dx,10
add dx,'A'

save_digit:

mov [bx],dl
cmp ax,0
jz intstr_end
dec bx
inc cx
jmp digits_start

intstr_end:

prefix_zeros:
cmp cx,[int_width]
jnb end_zeros
dec bx
mov byte ptr[bx], '0'
inc cx
jmp prefix_zeros
end_zeros:

mov ax,bx ; store string in ax for display later

ret

;function to print string form of whatever integer is in ax
;The radix determines which number base the string form takes.
;Anything from 2 to 36 is a valid radix
;in practice though, only bases 2,8,10,and 16 will make sense to other programmers
;this function does not process anything by itself but calls the combination of my other
;functions in the order I intended them to be used.

putint: 

push ax
push bx
push cx
push dx

call intstr
call putstring

pop dx
pop cx
pop bx
pop ax

ret

.data

string0 db 'chastelib test suite for Intel 16-bit Assembly on DOS',0xD,0xA,0
input_string_int db '100',0
