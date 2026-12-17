;these variables are used as the default controllers
;for the getstring and getline functions
;buf stores keyboard input during those functions
;count stores how many bytes were read
;last_char stores the last character read
;usually this will be a space, tab, or newline

buf db 0x100 dup '?'
count dw 0
last_char db 0

;read a key from keyboard using BIOS interrupt
;it returns the key data in the ax register
;ah contains the scan code
;al contains the ASCII code
;It also stores the ASCII code in last_char location

getchar:

mov ah,0 ;function 0 of next interrupt
int 0x16 ;interrupt for keyboard input
mov [last_char],al
mov al,[last_char] ;set lowest part of ax to key read

ret
