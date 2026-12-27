;Short Description of strlen:
;The strlen function gets the length of string in ax and returns it in ax
;This is the same algorithm used in my putstring function but is independent of an operating system.

;Long Description of strlen:
;The strlen function is rarely used but there are time when knowing the length of a string is helpful.
;First, I needed it for my chastext program when I wanted to compare strings
;To search for text in a file, I had to first get the length of the string which was being searched for.
;By knowing the string length, I can read that many bytes from the file.
;That way, if fewer bytes were read from the file than required, I can end the program without requiring strcmp to be called.
;Comparing incomplete data would give untrackable results.
;The second time I might need string length is when I am converting a number to a string in a specific radix using intstr.
;If I know how many characters are in the highest number in an integer sequence,
;I can then customize the integer width so that all digits are lined up.
;My chastelib library was designed with integer sequences as the priority.

strlen:

push bx
mov bx,ax       ;copy ax to bx. bx will be used as index to the string

strlen_start:   ;this loop finds the length of the string

cmp byte[bx],0  ;compare byte at address bx with 0
jz strlen_end   ;if comparison was zero, jump to loop end
inc bx
jmp strlen_start

strlen_end:
sub bx,ax       ;subtract start pointer from current pointer to get length of string
mov ax,bx       ;copy the string length back to ax
pop bx

ret
