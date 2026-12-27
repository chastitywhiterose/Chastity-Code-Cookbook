# Assembly Arithmetic Algorithms

16-bit BIOS Edition

# Preface

This book is meant to serve as an tutorial for those who have read my 16-bit DOS edition of Assembly Arithmetic Algorithms. If you have not read it yet, you can find it in both ebook and paperback editions:

<https://leanpub.com/assemblyarithmeticalgorithms-dos>

<https://www.projectqpub.com/books/assembly-arithmetic-algorithms>

It is recommended, but not required, to read the DOS book first because I already explained Assembly language for the 16 bit Intel CPU descendants of the 8086 processor. An understanding of this language is recommended to get the most benefit of this book.

However, because I give full working code examples and the means to Assemble and run these programs, you can copy and paste (or retype if you wish) these examples just for a greater understanding of the boot process of a computer. You won't need experience in programming but you will need to know how to install and use fasm or nasm for an assembler.

All examples run under the BIOS and do not require an operating system such as DOS, Linux, or Windows to run. However, you will need an operating system to run the QEMU PC emulator to load the programs onto a virtual computer that behaves like a computer at the stage where the BIOS detects hardware and tries to load your boot sector program instead of an operating system.

Because QEMU is Open Source and available for modern Linux or Windows, it will be as convenient to use as DOSBox was in the DOS version of Assembly Arithmetic Algorithms.

Other PC emulators like Oracle VirtualBox should also work equally well if you configure them to boot the file we will be creating in chapter 1.


# Chapter 1: Hello World

My first example will be displaying a message to the screen. Believe it or not, this is possible to do with a BIOS interrupt right from the start. The following putstring function will be used in the program using function 0xE of BIOS interrupt 0x10 which displays a character.

The text to the right of the semicolons are comments meant to explain my reasoning while writing the function, but are ignored by the assembler and only there for human benefit.

## putstring-bios.asm

```
putstring:

push ax
push bx
mov bx,ax              ;bx will be used as index to the string
mov ah,0xE             ;Select Function 0xE for interrupt 0x10
putstring_bios_beg:    ;putstring loop beginning
cmp byte[bx],0         ;compare this byte with 0
jz putstring_bios_end  ;if comparison was zero,end the loop
mov al,[bx]            ;load al register with this character
int 0x10               ;call the BIOS to print this character
inc bx
jmp putstring_bios_beg ;restart loop until we find a zero
putstring_bios_end:    ;putstring loop end
pop bx
pop ax

ret
```

The function should be saved in a file named "putstring-bios.asm" because it will be reused throughout this book. The putstring function is not a complete program by itself because we have not given it a string to print nor have we even written the main function.

The main function will be in a file named "main.asm" as is my usual convention for all my Assembly books.

## main.asm

```
org 0x7C00

main:

mov ax,string0
call putstring

jmp $

string0 db 'Hello World',0xD,0xA,0

include 'putstring-bios.asm'

times 510-($-$$) db 0
dw 0xAA55
```

The "org 0x7C00" tells the assembler that the code begins running at 0x7C00 when the BIOS loads the hard disk. I did not choose this address but the assembler must be informed so references to memory are correct.

The main function begins at the label "main:" and ends at the instruction "jmp $". This is an infinite loop that jumps to itself. Because this program is run at boot and there is no operating system to "return" or "exit" to, then the program must stay in this infinite loop or the emulator (or real PC if you tried to use one) won't know what to do.

The only thing happening inside the main function are these two lines:

```
mov ax,string0
call putstring
```

This loads the ax register with the memory location where string0 starts. The string is defined by the line:

```
string0 db 'Hello World',0xD,0xA,0
```

Finally, we must include the putstring function written earlier as part of this program. Assembly is much like the C Programming Language because you can include external files in your program just like this:

```
include 'putstring-bios.asm'
```

Every part of the program is written now, but there is one more step. We must tell the computer that the file is executable (can run as a program). Fortunately, this is easy to do.

The following two lines serve a special purpose. They ensure that the binary output file is recognized by the BIOS as a valid bootable hard disk. Not all disks are marked as bootable. To mark a disk as bootable, the last two bytes of the first 512 byte sector must be "55 AA"

```
times 510-($-$$) db 0
dw 0xAA55
```

Those commands will fill the extra space with zeros and then finish with the correct bytes.

Instead of the "times" directive, it is also possible to use a "dup" statement as part of data declaration.

```
db 510-($-$$) dup 0
```

Whichever you use, both **dup** and **times** are supported by the FASM and NASM assemblers. I know this because I have successfully assembled the same source code with both the FASM and NASM Assemblers.

There is one key difference though. See the note below if you are using NASM instead of FASM.

**NASM Note**: When assembling with NASM, you will need to use a percent sign with the include directive because NASM requires it. Do it like this:

```
%include 'putstring-bios.asm'
```

Once you have your source ready, the command to assemble will be this:

```
nasm main.asm -o main.bin
```

And the final step is to run it with QEMU. You have two options. Either the 32-bit emulator:

```
qemu-system-i386 -drive file=main.bin,format=raw
```

Or the 64-bit emulator:

```
qemu-system-x86_64 -drive file=main.bin,format=raw
```

In the end it doesn't matter which you use because the Assembly code is for 16-bit real mode which is the same as was used in the DOS book and it is the default mode the CPU boots into when you turn on a computer.

When you boot the main.bin file in QEMU, you will see something like:

```
Booting from Hard Disk...
Hello World
```

If you see this, it means that the putstring function I wrote for the BIOS is working correctly. The putstring functions for the BIOS is essential for future chapters because once we can print text, we can also print numbers after they are converted from text. This will be the subject of the next chapter.

## Real versus Protected Mode

There is a special process for switching to 32 or 64 bit protected modes. However these modes restrict you from accessing the hardware via the BIOS in the way I am teaching here.

For a look at programming in 32 or 64 bit Assembly programming, you might be interested in my Linux and Windows editions of Assembly Arithmetic Algorithms.

<https://leanpub.com/assemblyarithmeticalgorithms-Linux>

<https://leanpub.com/assemblyarithmeticalgorithms-windows>

# Chapter 2: Printing Integers

In the last chapter, I provided a version of the putstring function that works for the BIOS. If you happened to read the DOS edition of Assembly Arithmetic Algorithms, you might notice that it works very similar to the original function written for DOS. However, it writes characters one at a time until a zero byte is found.

But now that we have a way of printing strings, it is possible to print integers with a little bit of setup and writing some new functions.

The first, and most important of these new functions is intstr. It is identical to the function of the same name that was included in the DOS book. It takes the value of the ax register and converts it to a string. Then ax is loaded with the address of the newly created string.

It uses global variables to choose which radix will be used for displaying the number and also how many minimum digits (including leading zeros) are displayed. Each new function will go in its own file for organizational purposes.

## intstr.asm

```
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

mov bx,int_string_end-1 ;find address of lowest digit(just before the newline 0Ah)
mov cx,1

digits_start:

mov dx,0;
div word [radix]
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
mov byte[bx], '0'
inc cx
jmp prefix_zeros
end_zeros:

mov ax,bx ; store string in ax for display later

ret
```

The next function is called putint, and all it does is back up registers to the stack, then it calls intstr and putstring, then restores the registers to what they were before putint was called.

This function was necessary because intstr destroys whatever the original value of ax was. Using the stack with the push and pop instructions is a common and convenient way of saving and loading registers or memory variables in Assembly language. The stack was fully covered in the DOS book, but you will see the same technique a lot in this book.

## putint.asm

```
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
```

There is only one more small function we need to display things right. We need a way to go the next line after printing a number. The sequence 0D 0A in hexadecimal is the newline sequence defined like this:

- 0D Carriage Return (move cursor to left of screen)
- 0A Line Feed (move cursor down to next line)

The BIOS uses this standard sequence for the interrupt used in the putstring function. Operating Systems like DOS and Windows also used these characters to define the end of a line.

The putline function is not hard to understand but the way I wrote it is important. Like putint, it preserves the ax register so that we can temporarily load the string containing only the newline sequence and then call putstring on it. Then ax will be popped back to what it was. Writing a new line is a common enough operation that it deserves its own function. Here it is:

## putline.asm

```
;the next function which pushes ax to the stack
;moves the address of the line string and prints it with putstring
;then it pops the original value of ax back from the stack before the function returns
;this allows me to print a newline anywhere in the code without a single register changing

line db 0Dh,0Ah,0 ;a string containing only a newline

putline:
push ax
mov ax,line
call putstring
pop ax
ret
```

Now that all the functions we need are written, they will all be included into our next full Assembly program for the BIOS. Here is the full program:

## main.asm

```
org 0x7C00

main:
mov ax,string0
call putstring
mov word[radix],16    ;choose radix for integer output!
mov word[int_width],4 ;minimum width of digits
mov ax,0
mov bx,0x18
loop0:
call putline
call putint
inc ax
cmp ax,bx
jnz loop0
jmp $

string0 db 'BIOS Assembly Counting Program',0
include 'putstring-bios.asm'
include 'intstr.asm'
include 'putint.asm'
include 'putline.asm'

db 510-($-$$) dup 0 ;same as -> times 510-($-$$) db 0
dw 0xAA55 ;mark disk as boot sector
```

The output will look like this:

```
BIOS Assembly Counting Program
0000
0001
0002
0003
0004
0005
0006
0007
0008
0009
000A
000B
000C
000D
000F
0010
0011
0012
0013
0014
0015
0016
0017
```

You may notice that I made the creative choice of printing the numbers in hexadecimal. This is because using base ten (decimal) is not very helpful because computers use binary. Each 4 digits of binary equals 1 digit of hexadecimal.

Hexadecimal is therefore just the most convenient base to print things in, but feel free to change this line:

```
mov word[radix],16
```

To a number other than 16. You can use any base from 2 to 36 because my intstr function is flexible enough to handle almost anything.

Now that we can print arbitrary strings of text and numbers in all kinds of radixes, the standard library of text output is complete. The next step is getting input from the keyboard. The next chapter will cover this task.


# Chapter 3: Getting Keyboard Input

Getting keyboard input from the BIOS is actually not very hard. However, to make sure the input you are getting is accurate, I have created some useful functions we will add to the next program.

## putchar.asm

```
;a function for printing a single character that is the value of al

char: db 0,0

putchar:
push ax
mov [char],al
mov ax,char
call putstring
pop ax
ret
```

## putspace.asm

```
space db ' ',0 ;a string containing only a space

putspace:
push ax
mov ax,space
call putstring
pop ax
ret
```


Those functions may seem trivial, but they turn out to be quite useful for the next program. This program will use function 0 of interrupt 0x16 which returns the scan code in the upper half of ax (ah) and the ASCII code in the lower half of ax (al). It will then do some tests to check whether the ASCII code in al is in the printable range of 0x20 to 0x7E. If so, it will print a space after the hexadecimal numbers and then that character.

## main.asm

```
org 0x7C00

main:
mov ax,string0
call putstring
mov word[radix],16    ;choose radix for integer output!
mov word[int_width],4 ;minimum width of digits

loop0:
mov ah,0 ;function 0 of next interrupt
int 0x16 ;interrupt for keyboard input
call putint

cmp al,0x20 ;check if al is in printable range
jb not_char ;if not then jump to not_char label
cmp al,0x7E 
ja not_char

call putspace
call putchar ;print the character if it is in the range 0x20 to 0x7E

not_char:    ;jump here if character is outside range to print

call putline
jmp loop0

string0 db 'BIOS Keyboard Input Program',0xD,0xA,0

include 'putstring-bios.asm'
include 'intstr.asm'
include 'putint.asm'
include 'putline.asm'
include 'putchar.asm'
include 'putspace.asm'

db 510-($-$$) dup 0 ;same as -> times 510-($-$$) db 0
dw 0xAA55 ;mark disk as boot sector
```

Here is a sample output that results if I run the program and enter my name: "Chastity White Rose"

## sample output

```
2E43 C
2368 h
1E61 a
1F73 s
1474 t
1769 i
1474 t
1579 y
3920
1157 W
2368 h
1769 i
1474 t
1265 e
3920
1352 R
186F o
1F73 s
1265 e
```

One of the unique things about using this interrupt to get input from the keyboard is that it does not wait until you hit the enter key before it gives you instant feedback.

Unlike modern operating systems like Linux or Windows, input is not automatically line buffered. This makes it possible to design small text based games or applications where pressing a specific key results in a certain action happening in the program.

The presence of keyboard input can be wonderful for designing more complex programs, but there is something special that must be done as soon as programs start requiring more space than the default 512 sector which is loaded into the BIOS at the boot of a computer or emulator. In the next chapter, I will explain what can be done to load more data from a disk.

# Chapter 4: Expanding the Boot Program

So far, the functions I have provide for boot sector programs have been very small. However, in this chapter, I will intentionally be including functions after the boot sector. Beyond the first 512 bytes, the emulator will not automatically load any data on the disk.


Fortunately, another author has generously provided me some boot sector code that loads as much data from the boot disk as I need.

In the "Making A Boot Loader" section of the book: "Developing a Computer Operating System from Scratch", the author TINU TOM uses another BIOS interrupt to load more data from the disk.

That book is available at https://leanpub.com/OS-DEV

The difference between TINU TOM's book and mine is that he loads data from the disk and then switches to 32-bit protected mode. He then proceeds to construct an operating system in C, which I am not interested in.

In this chapter, I use a modified version of his boot code and load several new functions into a new program which asks the user to enter a string of text and then tells the user whether the string is a valid number or not.

There are 3 new function used in this program. They should be included as separate files for readability. I provide the source for all of them below and a small description.

## strint.asm

```
;this function converts a string pointed to by ax into an integer returned in ax instead
;it is a little complicated because it has to account for whether the character in
;a string is a decimal digit 0 to 9, or an alphabet character for bases higher than ten
;it also checks for both uppercase and lowercase letters for bases 11 to 36
;finally, it checks if that letter makes sense for the base.
;For example, G to Z cannot be used in hexadecimal, only A to F can
;The purpose of writing this function was to be able to accept user input as integers
;This function is improved with error checking and uses the new strint_error variable
;The program can check this value after the call and see how many errors happened.

strint_error db 0 ;declare a byte variable that keeps track of errors

strint:

mov bx,ax ;copy string address from ax to bx because ax will be replaced soon!
mov ax,0
mov byte[strint_error],0 ;set errors to 0 at the start of this function

read_strint:
mov cx,0 ; zero cx so only lower 8 bits are used
mov cl,[bx] ;copy byte/character at address bx to cl register (lowest part of cx)
inc bx ;increment bx to be ready for next character
cmp cl,0 ;compare this byte with 0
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

cmp cx,[radix] ;compare char with radix
jnb strint_end_error ;if this value is above or equal to radix, it is too high despite being a valid digit/alpha

mov dx,0 ;zero dx because it is used in mul sometimes
mul word [radix]    ;mul ax with radix
add ax,cx

jmp read_strint ;jump back and continue the loop if nothing has exited it

strint_end_error:  ;we jump here if there was an error with one of the chars
inc byte[strint_error] ;increment error counter because char invalid

strint_end: ;we jump here when no errors happened

ret
```

If you have read the DOS edition of Assembly Arithmetic Algorithms, you will notice that this is exactly the same strint function included in that book. It can convert any string to a number or mark a variable as an error if it failed for some reason. Usually the failure occurs if any characters don't match what is allowed in the the radix. The radix is a global variable that was included in the intstr.asm file.

Both intstr and strint share the global radix because they are inverse functions of each other. Just as intstr turned the number in ax into a string, strint turns whatever string ax points to back into an integer. If you are still confused, the main program of this chapter should clear it up.

## getchar-bios.asm

```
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

ret
```

The getchar function uses the same interrupt you saw in the chapter 3 program to get keyboard input. It is not very complicated but having it defined prevents confusion of what function 0 of BIOS interrupt 0x16 is doing.

What is more interesting are the variables defined before the getchar function. These global variables buf, count, and last_char have special meanings.

### buf

The buf address is where we define 0x100 (256 decimal) bytes of the question mark character. The getline function will be shown later.

### last_char

The last_char address is where we will store the last ASCII character read from the keyboard. Sometimes we will use this variable to check previously entered input for debugging purposes.

### count

The count variable is a useful way to keep track of how many characters are entered by the user in the getline function which will be given next.

## getline-bios.asm

```
getline:

mov bx,buf        ;address to store the bytes

getline_chars:

call getchar      ;reads one character and stores in al register
mov [bx],al       ;mov last character read into buffer

cmp al,0x08 ;check for backspace key
jz getline_backspace

;check if this character is in the proper range to be part of the string

cmp al,0x20       ;compare with 0x20 (space)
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
```

The getline function is designed to get a line of text from the user and print the characters as they are typed. It also allows for erasing characters with backspace. If you check the code, you will see that the hex code 0x08 is used to check for the backspace key.

But how did I know that 0x08 was the key for backspace? I used the programs from chapter 3 to test what codes I got for each key I pressed on my keyboard. The true purpose of the character input program was not just to show you how to read keyboard input, it also doubles as my test program if I need to account for special keys in future programs I write.

The following program will include all 3 of the previous function files as well as the functions included in chapters 1 through 3.

## main.asm

```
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
mov word[radix],10    ;choose radix for integer output!
mov word[int_width],1 ;minimum width of digits

loop0:

mov ax,prompt
call putstring

call getline
call putline

mov ax,string2
call putstring
mov ax,buf
call putstring
call putline

mov ax,string3
call putstring
mov ax,[count]
call putint
call putline

;test the string for a valid number
mov ax,buf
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
string0 db 'BIOS Keyboard Input Program',0xD,0xA,0
string1 db 'Enter a line of text:',0xD,0xA,0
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
```

Because some of the function header files are included after the boot sector marked by 0xAA55 as a valid boot sector, the main function begins with a short bootloader of an interrupt to load more data from the disk. The program then prints some messages and then enters an infinite loop which keeps asking the user to input text. Every time you enter a line of text and hit enter, it will repeat what the string is and tell you how many characters long it was. In the case of a valid number, it will also print the result.

## Example Input and Output

The make it clearer what the program does, here is a test file I did to show you exactly how it works.

```
Booting from Hard Disk...
Chaste Operating System
BIOS Keyboard Input Program
->Chandler
string: Chandler
length: 8
->Isaac
string: Isaac
length: 5
->Klebs
string: Klebs
length: 5
->Chastity
string: Chastity
length: 8
->White
string: White
length: 5
->Rose
string: Rose
length: 4
->I am the Vegan Virgin
string: I am the Vegan Virgin
length: 21
->1987
string: 1987
length: 4
strint: 1987
```

## The Basic Elements of an OS

I know it may not seem like a lot, but by the time you understand everything in this chapter, you can do almost anything. At this point, all four of my core functions: putstring, intstr, putint, and strint are included and compatible with booting from a 16 bit BIOS on a Intel machine.

We also have a few functions which can request input from the user via the keyboard. Using these, we can theoretically construct multiple programs and then allow the user to switch between them.

But we don't have a filesystem. That is okay because this is a toy OS for playing around. What we have instead is a bootable hard disk that can access all the memory available to the machine in 16-bit mode.

If you look at the boot loader, you will see that I requested the interrupt to load 31 sectors. Technically the program only has one additional sector to load in this program because it is less that 1024 bytes(a kilobyte).

If you do the math, 31 times 512 bytes is 15872. If we also count the boot sector of the first 512 bytes, we have a total program limit of 32 times 512 or 16384 bytes. That means 16 kilobytes of code and data we can add into this program. I don't expect it to get bigger than that, but it would even be safe to add more sectors and still fit within the 64 kilobyte memory limit.

# Chapter 5: String Tokens

In chapter 4, I showed you BIOS compatible functions for getting a line of text from the keyboard and also converting it into numbers with the strint function.

This chapter deals with something a little bit complex but one that is important enough that all operating systems must handle at some point. Splitting a string of text into smaller substrings or "tokens" is a common operation that needs to be done when a user wants to enter multiple words of text onto one line and then process each separately.

In this chapter, I provide a "getstrtok" function for getting tokenized strings from the keyboard and also finding the length of each substring with my own variation on the "strlen" function that normally exists in C, but is written in pure Assembly this time.

## getstrtok.asm

```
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
```

The beauty of the getstrtok function is that it automatically calls getline to get another line from the keyboard only when we run out of the tokens from the previous line. Part of the reason it works so well is because of the predictability of the getline function that I introduced in chapter 4. The getline function will only return strings that contain printable characters, spaces, and the final terminating zero.

The getstrtok function simply scans for the next space or zero character. If it is a space, it is changed to a zero and returned. Then the tok_beg address is changed to the place one byte after this terminator.

But if the final character was already zero, we change the tok_beg address to zero so that the next time getstrtok is called, it will detect that it needs to call getline again for more input.

## strlen.asm

```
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
```

The strlen function is used to find the length of the most recently found string token. In the main program below, you will see it used in order to print the number of characters in each token.

## main.asm

```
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
```

The main program for this chapter was slightly modified from the chapter 4 main program with the two new functions added and the "call getline" being changed to "call getstrtok" in the main loop.

To see it in action, consider the following example output from my test run of the program.

## Chapter 5 example input and output

```
Booting from Hard Disk...
Chaste Operating System
BIOS String Tokenizer Program
Enter a line of text to be split into tokens:
->My Little Pony Friendship is Magic
string: My
length: 2
->
string: Little
length: 6
->
string: Pony
length: 4
->
string: Friendship
length: 10
->
string: is
length: 2
->
string: Magic
length: 5
```

## Why do we need tokens?

You might wonder why we need to tokenize strings at all. The main use of this is when you need to run a program from an operating system and give it arguments to change the behavior of the program.

If you are a C programmer running under an existing operating system like Linux, Windows, or DOS, the operating system takes care of this for you through variables traditionally called argc and argv. Since the programs in this book only use BIOS functions and there is no file system, this is slightly less useful.

But you will understand why I went to the trouble of this when I introduce my calculator program in a future chapter.