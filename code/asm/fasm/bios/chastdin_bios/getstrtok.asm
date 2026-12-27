getstrtok:

;test if there is an input string available
;if not, we get a line from the keyboard
cmp word[tok_beg],0
jz getstrtok_getline
jmp getstrtok_next

getstrtok_getline:
call getline
mov [tok_beg],ax ;move address of input line to [tok_beg]
add ax,[count]   ;add the count of input line to ax
mov [tok_end],ax ;move the ending of the line to [tok_end]
mov ax,[tok_beg]
ret
;next, proceed to process the input into tokens

getstrtok_next:
mov bx,[tok_beg] ;index token with bx register

getstrtok_next_loop:

mov al,[bx]    ;load al with the character here

cmp al,0x00      ;compare with 0x00 (zero)
jz tok_end_zero  ;jump if above to getstring_end label
cmp al,0x20      ;compare with 0x20 (space)
jz tok_end_space ;jump if below to getstring_end label

;if neither jump happened, keep looking for delimiter
inc bx              ;increment address where next byte is stored
jmp getstrtok_next_loop ;jump back to start of loop and keep reading

tok_end_zero:
mov ax,[tok_beg]
mov word[tok_beg],0 ;set token beginning address to zero
ret

tok_end_space:
mov byte[bx],0 ;end this string token with zero
mov ax,[tok_beg]
inc bx
mov [tok_beg],bx
ret

tok_beg dw 0 ;beginning address of current token
tok_end dw 0 ;ending address of all tokens