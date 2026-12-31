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

mov ax, offset string0
call putstring

mov ax,4C00h ;DOS system call number ah=0x4C to exit program with ah=0x00 as return value
int 21h      ;DOS interrupt to exit the program with numbers on previous line

include chastelib16.uasm

.data

string0 db 'chastelib test suite for Intel 16-bit Assembly on DOS',0xD,0xA,0
input_string_int db '100',0
