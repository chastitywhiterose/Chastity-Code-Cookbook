org 0x7C00

main:

;ChasteOS Boot Loader
mov bx,0x7E00 ; Memory offset to which kernel will be loaded
mov ah,0x02   ; Bios Read Sector Function
mov al,31     ; No. of sectors to read(512 bytes per sector)
mov ch,0x00   ; Select Cylinder 0 from harddisk
mov dh,0x00   ; Select head 0 from hard disk
mov cl,0x02   ; Start Reading from Second sector(Sector just after boot sector)
int 0x13      ; Bios Interrupt Relating to Disk functions

mov ax,ostitle
call putstring

mov ax,string0
call putstring
mov ax,string1
call putstring

mov word[radix],10    ;choose radix for integer output!
mov word[int_width],1 ;minimum width of digits

loop0:

mov ax,prompt
call putstring

call getstrtok
mov si,ax
call putline

mov ax,string2
call putstring
mov ax,si
call putstring
call putline

mov ax,string3
call putstring
mov ax,si
call strlen
call putint
call putline

;test the string for a valid number
mov ax,si
call strint
cmp byte[strint_error],0
jnz loop0 ;restart the loop and ignore on error
mov bx,ax ;otherwise, save it in bx temporarily

;if there was no error in strint function
;print the number returned from it
mov ax,string4
call putstring
mov ax,bx
call putint
call putline

jmp loop0

ostitle db 'Chaste Operating System',0xD,0xA,0
string0 db 'BIOS String Tokenizer Program',0xD,0xA,0
string1 db 'Enter a line of text to be split into tokens:',0xD,0xA,0
string2 db 'string: ',0
string3 db 'length: ',0
string4 db 'strint: ',0
prompt  db '->',0

;output and conversion related functions
;each function is in a separate file
include 'putstring-bios.asm'
include 'intstr.asm'
include 'putint.asm'
include 'putline.asm'
include 'putchar.asm'
include 'putspace.asm'
include 'strint.asm'

db 510-($-$$) dup 0 ;same as -> times 510-($-$$) db 0
dw 0xAA55 ;mark disk as boot sector

;These header files are included after the bootloader!
include 'getchar-bios.asm'
include 'getline-bios.asm'

;these functions are new for chapter 5
include 'getstrtok.asm'
include 'strlen.asm'

