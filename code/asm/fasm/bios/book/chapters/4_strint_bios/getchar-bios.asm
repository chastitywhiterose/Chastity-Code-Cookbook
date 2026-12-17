;these variables are used as the default controllers
;for the getstring and getline functions
;buf stores keyboard input during those functions
;count stores how many bytes were read
;last_char stores the last character read
;usually this will be a space, tab, or newline

buf db 0x100 dup '?'
count dw 0
last_char db 0

;read only 1 byte using DOS Read system call.
;this function is the only place in my source where I read from standard input
;this keeps my code simple because even reading 1 character
;requires this long series of stack commands
;if I tried to use the Read system call in multiple places,
;it would lead to a lot of code bloat in both source and binary
;getstring and getline both use this function for all input

getchar:

push bx
push cx
push dx

mov ah,0 ;function 0 of next interrupt
int 0x16 ;interrupt for keyboard input

mov [last_char],al

xor ax,ax          ;set ax to zero
mov al,[last_char] ;set lowest part of ax to key read

pop dx
pop cx
pop bx

ret