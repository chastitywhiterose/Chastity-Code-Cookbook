;summary
;the getline function is the reverse function of putstring
;instead of printing a string to standard output
;it reads a string from standard input (AKA the keyboard)

;details
;the getline function is designed to get a string of text
;which is terminated by whitespace or any non printable character
;the idea is that multiple strings can be passed on one line
;separated by spaces, similar to command line arguments
;this function was written for the specific purpose of converting any of
;my programs that used command line arguments to read from stdin instead

getline:

mov bx,buf        ;address to store the bytes

getline_chars:

call getchar      ;reads one character and stores in al register
mov [bx],al       ;mov last character read into buffer

cmp al,0x08 ;check for backspace key
jz getline_backspace

;check if this character is in the proper range to be part of the string

cmp al,0x20       ;compare with 0x21 (!=exclamation)
jb getline_end  ;jump if below to getline_end label
cmp al,0x7E       ;compare with 0x7E (tilde)
ja getline_end  ;jump if above to getline_end label

;if neither jump happened, keep the character and
call putchar        ;print the character that was typed
inc bx              ;increment address where next byte is stored
jmp getline_chars ;jump back to start of loop and keep reading

getline_backspace:
call putchar ;move cursor back by printing 0x08
mov al,0x20 
call putchar ;replace the last character with space
mov al,0x08
call putchar ;move cursor back again with 0x08
dec bx
jmp getline_chars 

getline_end:

mov byte[bx],0 ;terminate this string with a zero

sub bx,buf     ;subtract buf from current bx to get length
mov [count],bx ;store the length of string in count variable

mov ax,buf ;mov the buffer address to ax for returning the string

ret
