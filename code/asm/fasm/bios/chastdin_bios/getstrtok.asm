getstrtok:

;test if there is an input string available
cmp word[tok_beg],0
jz getstrtok_getline
jmp getstrtok_end

getstrtok_getline:
call getline
mov [tok_beg],ax ;move address of input line to [tok_beg]
add ax,[count]   ;add the count of input line to ax
mov [tok_end],ax ;move the ending of the line to [tok_end]
ret

getstrtok_end:

ret

tok_beg dw 0 ;beginning address of current token
tok_end dw 0 ;ending address of all tokens