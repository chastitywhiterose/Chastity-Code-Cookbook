# C Without Printf

Build a Low-Level I/O Library From Ground Zero

# Preface

In this book, I intend to give new programmers a quick introduction to the C Programming Language, its history, and how to use it for the problems it was designed to be used for. The C language refuses to die, despite bogus claims from online trolls who are probably not very good programmers.

In 1973, Dennis Ritchie and Ken Thompson rewrote the Unix operating system from PDP-11 Assembly language into C. Until this time, high-level languages were just too slow to be usable on the hardware available. C changed the world because it became a Portable Assembly Language. That is, each operating system with a C compiler can translate C code into Assembly language.

In 1978, Brian Kernighan and Dennis Ritchie published the first edition of the book: The C Programming Language. This book became the unofficial standard for how programmers learned to use the language.
A second edition of the book was published in 1988, which reflected some improvements since the original book after the language had evolved. This book is still [available](https://www.amazon.com/dp/0131103628) and is essential for anyone who needs a complete understanding of the language.

In 1989, the language was standardized by the American National Standards Institute. This is referred to as ANSI for short, and is the origin of the **-ansi** compiler flag, which is used in popular compilers like GCC and Clang. Having a standard is important for making programs that can run on the maximum number of possible machines, despite them having different Central Processing Units(like Intel, ARM, or RISC-V) and operating systems(Linux, DOS, Windows, macOS). Because of C's reputation as a Portable Assembly Language, it is usually recommended by experts as a great programming language to start with if you have not done programming before.

I was born in 1987, and am blessed to see how far technology has improved during my lifetime. I have also seen many failed attempts to replace C with newer languages such as Java, Rust, and Zig. However, people are mistaken about the reasons the C programming language has been in use for over 50 years since it was invented as an extension of the B programming language. When I was 14, I learned C, and now, at the age of 39, I have 25 years of experience using it as my dominant language.

People who have read my Assembly Arithmetic Algorithms series will feel at home in this book because I use it to teach fundamental computer science principles, even when this requires teaching difficult subjects like pointers. It is worth mentioning that every single program from my Assembly books started as a C program first because it is the fastest language for me to write new tools in and finish designing them before I model the Assembly program to behave the same way.

The reason that this book is titled "C Without Printf" is because it shows how to build an input/output library from more basic low-level functions. Although **printf** is an extremely useful function that is part of the C Standard Library, programmers tend to rely on it so much that they don't learn the bits and bytes that make up the numbers and strings they are trying to print.

My opinion on the printf function is the same as my opinion on other programming languages like C++, Java, and Python. These languages do a lot of extra things for the programmer and, in my opinion, have caused some of them to become lazy and just let compilers and standards organizations bring them new features and functions rather than learning anything about how computers work.

Such programmers may get started programming and may even write useful and fun programs, but then when they learn a new programming language or face a new problem, they are left without the fundamental knowledge to solve it. My book is intended to fix this failure of how computer programming is taught.

To sum this book up in a sentence: You must learn to walk before you can drive a car. By this, I mean that you will move slower at first, but when the road is covered in ice and it is unsafe to drive, you can remember how to walk the difficult path through the grass, dirt, and snow.

***Where we're going, we don't need roads" - Christopher Lloyd in Back to the Future(1985)***

# Introduction

Before we can begin programming in C, we must decide on which tools we will need. In this book, I only promote Free and open-source tools. What this means to the layperson is that they will be available in some form regardless of which Operating System you are using. I personally use Debian Linux for writing all of my books and programming. I recommend Debian or something similar to it for your introduction to Linux as an operating system.

## Installing GCC on Linux

If you are using Debian or Ubuntu Linux, installing the GCC compiler is as simple as:

```
sudo apt install gcc
```

If you are using a different Linux distribution, see the official documentation for it to see what is required to install it, or perhaps check if it is already installed. This is more common than you might think.

## Installing GCC on Windows

However, I expect that most of my readers have a computer with the Windows operating system installed since the computer was purchased. Don't worry, you can still follow along!

### Method 1: Scoop

When I bought my Windows 11 laptop, I set up [Scoop](https://scoop.sh/) to be my command-line installer. Then I installed GCC so that I could always have it available from the command line on Windows, just like I could in Linux.

Scoop is pretty easy to use as a command-line package manager for not only GCC but also other applications and games that you might not have heard of. I highly recommend it as something to try for people getting started programming on Windows. If you follow the directions, it is not hard.

<https://scoop.sh/>

After you have installed Scoop, use this command:

```
scoop install gcc
```

### Method 2: w64devkit

Besides Scoop, another method that I tend to use myself is w64devkit: a software kit developed by [skeeto](https://github.com/skeeto) on GitHub, which is a convenient way to get a working copy of GCC and other useful tools that may assist you in programming on Windows.

By downloading [w64devkit](https://github.com/skeeto/w64devkit), you get [Mingw-w64 GCC](https://www.mingw-w64.org/), [GNU Make](https://www.gnu.org/software/make/), and [busybox](https://frippery.org/busybox/). These tools will allow you to compile and run C programs, run advanced tasks with makefiles for GNU Make, and run most Linux commands (ls, cat, etc.).

The reason I recommend it is because it allows you to develop any program exactly the way you would on Linux without having to install Linux. Most people don't use Linux unless they are already into programming. If you are getting your start with C programming and your computer has Windows, then you will benefit from this section.

Go to the repository here and go to the releases page. You will find several releases. You will be fine going with the latest version, whichever it is.

<https://github.com/skeeto/w64devkit/releases>

The files with "x64" in their name refer to the modern Windows version that runs on 64-bit processors (usually this means Windows 7, 8, 10, or 11). Most of the time, this is what you want.

At the time of this writing, the latest version of w64devkit is [2.4.0](https://github.com/skeeto/w64devkit/releases/tag/v2.4.0). This means that the file to download is:

`w64devkit-x64-2.4.0.7z.exe`

Run the executable, and it will allow you to extract the files into their full folder. Inside will be a file named:

`w64devkit.exe`

If you run it, you will be inside a little environment that operates a lot like Linux. You can run gcc and compile the same way you would in Linux.

There are other ways to install GCC on Windows. However, all of them will give you the ability to type gcc into the terminal or console to compile and run your C code.

Once it is installed correctly, you can enter `gcc` and get the message:

```
gcc: fatal error: no input files
compilation terminated.
```

You can also check which version of GCC is installed with "gcc --version". For example, on my machine it reveals:

```
gcc (Debian 12.2.0-14+deb12u1) 12.2.0
Copyright (C) 2022 Free Software Foundation, Inc.
This is free software; see the source for copying conditions. There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
```

After you have installed GCC, or perhaps another C compiler (Clang also works well), you will need to create a text file in a text editor. There are many good text editors, and you can use whatever is already installed on your operating system. However, if you are looking for an editor with syntax highlighting for C programming, I highly recommend either Geany for any OS or Notepad++ for Windows.

<https://www.geany.org/>

<https://notepad-plus-plus.org/>

## The First Program

Once you have installed GCC and your favorite text editor, create the following file:

```
#include <stdio.h>

int main(int argc, char *argv[])
{
 char s[]="Hello World\n";
 int count=0;
 const char *p=s;
 while(*p){p++;}
 count=p-s;
 fwrite(s,1,count,stdout);
 return 0;
}
```

The command to compile and run this program, assuming its name was main.c, would be:

```
gcc -Wall -ansi -pedantic main.c -o main && ./main
```

You should see this message in your terminal:

```
Hello World
```

The flags "-Wall -ansi -pedantic" as part of that command compile with very strict conformance to standards. Fun fact: I use those flags specifically because they were recommended in the FreeBSD Developers' Handbook.

<https://docs.freebsd.org/en/books/developers-handbook/tools/#tools-compiling>

FreeBSD is an operating system based on Unix. It works very similarly to Linux, but the main reason I refer to it is because of all the open-source tools it recommends.

One thing that I do in my own development is create a makefile with different rules for compiling my source code. You can see it below for reference.

## makefile

```
strict:
	gcc -Wall -ansi -pedantic main.c -o main && ./main
strip:
	gcc -Wall -ansi -pedantic main.c -o main -s
simple:
	gcc main.c -o main && ./main
clang:
	clang -Wall -ansi -pedantic main.c -o main && ./main
tcc:
	tcc main.c -o main && ./main
zig:
	zig cc -Wall -ansi -pedantic main.c -o main && ./main
```

The make utility is really easy to use. Just typing "make" at the command line will use the first rule in the makefile which compiles and runs it with the strict flags. The other rules are mostly for testing other compilers. For example, "make tcc" compiles with the [Tiny C Compiler](https://bellard.org/tcc/) by Fabrice Bellard. For context, Fabrice is also the genius guy who made QEMU, the PC emulator, and FFmpeg, the video/audio media converter.

If you have followed the directions for installing a C compiler and running the first program, you are on your way to becoming a great programmer. I will be explaining each line of the program and providing alternative ways you might like to print text.

It might seem basic right now, but there is a specific reason I used fwrite to display the output instead of cheating with printf or fputs. I believe that to use the C language effectively, someone must get comfortable with data types, arrays, and pointers as soon as possible rather than learning to do things the wrong way and then quitting when they get frustrated. I promise you, it does get easier rather than harder.

# Chapter 1: Commentary on The First Program

In the introduction, I showed you the full source of a program that displays "Hello World" to the terminal. This chapter will analyze it in more detail because it is a good example of a well written program.

A C program can include comments right inside the source. The following is the same program except with the comments included. I will explain more what each of these lines are actually doing.

```
/*include the standard input output library*/
#include <stdio.h>
/*the main function where all C programs begin*/
int main(int argc, char *argv[])
{
 /*an array of characters*/
 char s[]="Hello World\n";
 /*used to count how many bytes will be written*/
 int count=0;
 /*pointer used to find terminating zero of string*/
 const char *p=s;
 /*loop until zero found and immediately exit*/
 while(*p){p++;}
 /*count is the difference of pointers p and s*/
 count=p-s;
 /*https://cppreference.com/w/c/io/fwrite.html*/
 fwrite(s,1,count,stdout);
 /*return to operating system with exit code 0*/
 return 0;
}
```

## Each Line Explained

```
#include <stdio.h>
```

The #include directive literally copies and pastes the full contents of the file given inside the lesser and greater signs. In this case, these symbols mean that it is a standard library header file which is provided along with the installed compiler. The file "stdio.h" is always provide because the standard mandates it. Inside it are many functions, although the one we are interested in is fwrite, which is on a later line.

```
int main(int argc, char *argv[])
```

All programs begin at a function named main. The main function contains variables named argc and argv. They are not used in this program but I will teach you the proper usage of these in a future chapter. For now, remember the types "int" and "char".

An int is a short name for integer, which can be any whole number such as 0, 1, 2, 3, etc. but can not be fractional such as 2.5 or 3.14. Fractional numbers are referred to as floating point variables but we are not using them right now.

A char is a short name for an character. Technically it is also an integer because C uses 8-bit bytes as characters. Therefore a character can be anything from 0 to 255 if the number is unsigned(a type of integer that is always positive), or it can be from -128 to +127 if the number is signed(a type that can contain positive and negative numbers.).

Finally, take note that int is defined as type int. This means that the function will return a number as an exit code when it returns to the operating system.

```
{
```

The opening curly brace always follows a function name and its arguments. It can occur on the same line or it can follow on the line after. I prefer it on the line afterwards because I find it more readable to my eyes.

```
 char s[]="Hello World\n";
```

This is a character array named s. The `[]` means that it is a constant array. You can initialize an array constant only once, but it can be read or written to an infinite number of times. The purpose of the s array is to be used as a message sent to the screen.

```
 int count=0;
```

The count variable is created and initialized to 0. It will later be updated with some arithmetic later.

```
 const char *p=s;
```

The p variable is named p because it is my short name for a pointer. The asterisk prefixing the name of it means that we want it to be a pointer instead of a regular character. In this case, it points to a constant array of characters. By this I mean that the location of those characters is constant, but that does not mean that p will always point to the same location. Here, p is initialized to s, meaning that it points to the first character of the s array.

```
 while(*p){p++;}
```

This one line magic trick is a loop. We know that p points to the address of the first character in s. However, an asterisk prefixing it refers to the actual character pointed to.

The "while" keyword has a conditional statement in the parenthesis next to it. This means that *p will begin at the letter 'H' in the s string. However, inside the curly brackets next to it, we see the statement "p++;". This means that we are adding 1 to the address pointed to by p. Therefore, it starts as the 'H' but then will go to 'e','l','l','o',' ','W','o','r','l','d','\n', and finally the hidden zero byte.

The zero byte is something that a C compiler always adds whenever we define a string constant in double quotation marks. As soon as p points to the zero byte, the while loop will end. This happens because 0 means false but any other number means true. The statement will be true while p passes through all the other characters, but is immediately false when the zero byte is encountered.

Also, in case you are wondering, the character '\n' means a newline character. This is what usually happens when you press the enter key, but here we have included it manually.

You may also notice that we used curly braces to define the beginning and end of the while loop. It seems silly because this loop only has one statement, but in larger loops, you will require this for readability.

```
 count=p-s;
```

Here the count variable is updated to have the exact number of characters in the string. Remember, after the loop, p points to the address of character zero but s still starts at the 'H' in "Hello World\n". So what we have done is say that count is equal to address p minus address s. This will always be a positive number that represents how many characters are in the string. Therefore, now you can see that the only reason we did the while loop was to seek ahead and find the zero so we could do this essential subtraction operation.

```
 fwrite(s,1,count,stdout);
```

Now we get to use the fwrite function. This function takes 4 arguments. The best documentation page for it is here:

<https://cppreference.com/w/c/io/fwrite.html>

I will attempt to summarize these four arguments in my own way.

1. pointer to an array, buffer, string, struct, etc. The actual data pointed to can be of any type. For this program we have used s as the address because it is where our array is.
2. size of the data type being written. This is 1 for this example because a char is always 1 byte in size.
3. count of how many items are being written. We have already obtained the number of characters in the string with the previous lines, so we use it for the third argument to fwrite.
4. The fourth and final argument is the file stream to send the data to. The name stdout refers to standard output. This is an output stream that is always available in a C program right from the start. Anything sent to it shows up on the screen. Remember that the terminal is considered a special case of a file but is different than the kind of file you open in a text editor.

```
 return 0;
```

Now that the job of writing the text to the terminal is done, there is nothing left to do except return to the operating system. The "return 0;" statement returns the number zero back to the OS, which usually means that no errors happened.

```
}
```

The last line is just the closing curly brace of the main function. You must be sure to include it because it is essential for the compiler to keep the boundaries or where a function, loop, or other block of code begins and ends.

## Bonus Exercise

The following program is the same as before, except that a new loop was added to print he string in reverse after it was printed forwards.

```
/*include the standard input output library*/
#include <stdio.h>
/*the main function where all C programs begin*/
int main(int argc, char *argv[])
{
 /*an array of characters*/
 char s[]="Hello World\n";
 /*used to count how many bytes will be written*/
 int count=0;
 /*pointer used to find terminating zero of string*/
 const char *p=s;
 /*loop until zero found and immediately exit*/
 while(*p){p++;}
 /*count is the difference of pointers p and s*/
 count=p-s;
 /*https://cppreference.com/w/c/io/fwrite.html*/
 fwrite(s,1,count,stdout);
 /*a second loop to print the string backwards*/
 while(p!=s)
 {
  p--;
  fwrite(p,1,1,stdout);
 }
 /*return to operating system with exit code 0*/
 return 0;
}
```

When you run it, you should see the following output.

```
Hello World

dlroW olleH
```

I want you to think about why the new loop prints the character array backwards. It is okay if you don't understand it completely right now, but it will become more clear later when I teach you about conditional statements and comparisons.

# Chapter 2: Reusing Code with Functions

In chapter 1, I showed how we can use a char pointer to index an array of characters, which is commonly referred to as a string. Pointers are one of the strengths of the C language and it is why I have chosen to introduce the concept at the beginning of this book.

Besides having pointers to data types such as: char, short, int, long

It is also possible to have pointers to other functions. The following example introduces a function called putstring that contains all the code that used to be in the main function. It allows us to call the function multiple times with different strings. Take a look at it below.

## putstring and putstr

```
/*include the standard input output library*/
#include <stdio.h>

int putstring(const char *s)
{
 int count=0;              /*used to count how many bytes will be written*/
 const char *p=s;          /*pointer used to find terminating zero of string*/
 while(*p){p++;}           /*loop until zero found and immediately exit*/
 count=p-s;                /*count is the difference of pointers p and s*/
 fwrite(s,1,count,stdout); /*https://cppreference.com/w/c/io/fwrite.html*/
 return count;             /*return how many bytes were written*/
}

int (*putstr)(const char *)=putstring;

int main(int argc, char *argv[])
{
 putstring("Hello World!\n");
 putstring("The putstring function can print any string!\n");
 putstr("putstr is a pointer to putstring.\n");
 putstr("Which makes it shorter name to call the same function!\n");
 return 0;
}
```

Notice that calling the putstr function is the same as calling putstring by its full name. Pointers work that way and allow us to use the original object by a different name. 

But you might wonder, why didn't I just call the function putstr to begin with and drop the longer name? For such a small sample, I didn't need to use a function pointer, but there have been other programs where I did it for efficiency. For example, a function might have two versions: debug and release. The debug function might print extra data and write to the standard error handle, but the release version might print less information or nothing at all.

Using a function pointer allows us to reassign a function name to different functions arbitrarily, however there is a limit to this madness. The function pointer must still have the same prototype. In the last example, both putstring and putstr have the same return type of int and both take one argument which is a const char *.

Writing functions and calling them can save space and make programs smaller if your functions are written well. To teach you this effectively, I will be introducing two new functions which both make use of putstring. Look at this next example.

## intstr and putint

```
/*include the standard input output library*/
#include <stdio.h>

int putstring(const char *s)
{
 int count=0;              /*used to count how many bytes will be written*/
 const char *p=s;          /*pointer used to find terminating zero of string*/
 while(*p){p++;}           /*loop until zero found and immediately exit*/
 count=p-s;                /*count is the difference of pointers p and s*/
 fwrite(s,1,count,stdout); /*https://cppreference.com/w/c/io/fwrite.html*/
 return count;             /*return how many bytes were written*/
}

int (*putstr)(const char *)=putstring;

#define usl 0x100 /*usl stands for Unsigned or Universal String Length.*/
char int_string[usl+1]; /*global string which will be used to store string of integers. Size is usl+1 for terminating zero*/

/*radix or base for integer output. 2=binary, 8=octal, 10=decimal, 16=hexadecimal*/
int radix=2;
/*default minimum digits for printing integers*/
int int_width=1;

char *intstr(unsigned int i)    /*Chastity's supreme integer to string conversion function*/
{
 int width=0;                   /*the width or how many digits including prefixed zeros are printed*/
 char *s=int_string+usl;        /*a pointer starting to the place where we will end the string with zero*/
 *s=0;                          /*set the zero that terminates the string in the C language*/
 while(i!=0 || width<int_width) /*loop to fill the string with every required digit plus prefixed zeros*/
 {
  s--;                          /*decrement the pointer to go left for correct digit placing*/
  *s=i%radix;                   /*get the remainder of division by the radix or base*/
  i/=radix;                     /*divide the input by radix*/
  if(*s<10){*s+='0';}           /*convert digits 0 to 9 to the ASCII character for that digit*/
  else{*s=*s+'A'-10;}           /*for digits higher than 9, convert to letters starting at A*/
  width++;                      /*increment the width so we know when enough digits are saved*/
 }
 return s;                      /*return this string to be used by putstr,printf,std::cout or whatever*/
}

void putint(unsigned int i)
{
 putstr(intstr(i));
}

int main(int argc, char *argv[])
{
 int a=0,b=0x100;
 putstring("We can print numbers now!\n");
 
 while(a<b)
 {
  radix=2;
  int_width=8;
  putint(a);
  putstr(" ");
  radix=16;
  int_width=2;
  putint(a);
  putstr(" ");
  radix=10;
  int_width=3;
  putint(a);

  if(a>=0x20 && a<=0x7E)
  {
   putstr(" ");
   fwrite(&a,1,1,stdout);
  }

  putstr("\n");
  a+=1;
 }
 
 putstr("putstr prints strings\n");
 putstr("intstr converts numbers into strings\n");
 putstr("putint calls both functions to print integers\n");
 return 0;
}
```

The output of the above program looks like this:

```
We can print numbers now!
00000000 00 000
00000001 01 001
00000010 02 002
00000011 03 003
00000100 04 004
00000101 05 005
00000110 06 006
00000111 07 007
00001000 08 008
00001001 09 009
00001010 0A 010
00001011 0B 011
00001100 0C 012
00001101 0D 013
00001110 0E 014
00001111 0F 015
00010000 10 016
00010001 11 017
00010010 12 018
00010011 13 019
00010100 14 020
00010101 15 021
00010110 16 022
00010111 17 023
00011000 18 024
00011001 19 025
00011010 1A 026
00011011 1B 027
00011100 1C 028
00011101 1D 029
00011110 1E 030
00011111 1F 031
00100000 20 032  
00100001 21 033 !
00100010 22 034 "
00100011 23 035 #
00100100 24 036 $
00100101 25 037 %
00100110 26 038 &
00100111 27 039 '
00101000 28 040 (
00101001 29 041 )
00101010 2A 042 *
00101011 2B 043 +
00101100 2C 044 ,
00101101 2D 045 -
00101110 2E 046 .
00101111 2F 047 /
00110000 30 048 0
00110001 31 049 1
00110010 32 050 2
00110011 33 051 3
00110100 34 052 4
00110101 35 053 5
00110110 36 054 6
00110111 37 055 7
00111000 38 056 8
00111001 39 057 9
00111010 3A 058 :
00111011 3B 059 ;
00111100 3C 060 <
00111101 3D 061 =
00111110 3E 062 >
00111111 3F 063 ?
01000000 40 064 @
01000001 41 065 A
01000010 42 066 B
01000011 43 067 C
01000100 44 068 D
01000101 45 069 E
01000110 46 070 F
01000111 47 071 G
01001000 48 072 H
01001001 49 073 I
01001010 4A 074 J
01001011 4B 075 K
01001100 4C 076 L
01001101 4D 077 M
01001110 4E 078 N
01001111 4F 079 O
01010000 50 080 P
01010001 51 081 Q
01010010 52 082 R
01010011 53 083 S
01010100 54 084 T
01010101 55 085 U
01010110 56 086 V
01010111 57 087 W
01011000 58 088 X
01011001 59 089 Y
01011010 5A 090 Z
01011011 5B 091 [
01011100 5C 092 \
01011101 5D 093 ]
01011110 5E 094 ^
01011111 5F 095 _
01100000 60 096 `
01100001 61 097 a
01100010 62 098 b
01100011 63 099 c
01100100 64 100 d
01100101 65 101 e
01100110 66 102 f
01100111 67 103 g
01101000 68 104 h
01101001 69 105 i
01101010 6A 106 j
01101011 6B 107 k
01101100 6C 108 l
01101101 6D 109 m
01101110 6E 110 n
01101111 6F 111 o
01110000 70 112 p
01110001 71 113 q
01110010 72 114 r
01110011 73 115 s
01110100 74 116 t
01110101 75 117 u
01110110 76 118 v
01110111 77 119 w
01111000 78 120 x
01111001 79 121 y
01111010 7A 122 z
01111011 7B 123 {
01111100 7C 124 |
01111101 7D 125 }
01111110 7E 126 ~
01111111 7F 127
10000000 80 128
10000001 81 129
10000010 82 130
10000011 83 131
10000100 84 132
10000101 85 133
10000110 86 134
10000111 87 135
10001000 88 136
10001001 89 137
10001010 8A 138
10001011 8B 139
10001100 8C 140
10001101 8D 141
10001110 8E 142
10001111 8F 143
10010000 90 144
10010001 91 145
10010010 92 146
10010011 93 147
10010100 94 148
10010101 95 149
10010110 96 150
10010111 97 151
10011000 98 152
10011001 99 153
10011010 9A 154
10011011 9B 155
10011100 9C 156
10011101 9D 157
10011110 9E 158
10011111 9F 159
10100000 A0 160
10100001 A1 161
10100010 A2 162
10100011 A3 163
10100100 A4 164
10100101 A5 165
10100110 A6 166
10100111 A7 167
10101000 A8 168
10101001 A9 169
10101010 AA 170
10101011 AB 171
10101100 AC 172
10101101 AD 173
10101110 AE 174
10101111 AF 175
10110000 B0 176
10110001 B1 177
10110010 B2 178
10110011 B3 179
10110100 B4 180
10110101 B5 181
10110110 B6 182
10110111 B7 183
10111000 B8 184
10111001 B9 185
10111010 BA 186
10111011 BB 187
10111100 BC 188
10111101 BD 189
10111110 BE 190
10111111 BF 191
11000000 C0 192
11000001 C1 193
11000010 C2 194
11000011 C3 195
11000100 C4 196
11000101 C5 197
11000110 C6 198
11000111 C7 199
11001000 C8 200
11001001 C9 201
11001010 CA 202
11001011 CB 203
11001100 CC 204
11001101 CD 205
11001110 CE 206
11001111 CF 207
11010000 D0 208
11010001 D1 209
11010010 D2 210
11010011 D3 211
11010100 D4 212
11010101 D5 213
11010110 D6 214
11010111 D7 215
11011000 D8 216
11011001 D9 217
11011010 DA 218
11011011 DB 219
11011100 DC 220
11011101 DD 221
11011110 DE 222
11011111 DF 223
11100000 E0 224
11100001 E1 225
11100010 E2 226
11100011 E3 227
11100100 E4 228
11100101 E5 229
11100110 E6 230
11100111 E7 231
11101000 E8 232
11101001 E9 233
11101010 EA 234
11101011 EB 235
11101100 EC 236
11101101 ED 237
11101110 EE 238
11101111 EF 239
11110000 F0 240
11110001 F1 241
11110010 F2 242
11110011 F3 243
11110100 F4 244
11110101 F5 245
11110110 F6 246
11110111 F7 247
11111000 F8 248
11111001 F9 249
11111010 FA 250
11111011 FB 251
11111100 FC 252
11111101 FD 253
11111110 FE 254
11111111 FF 255
putstr prints strings
intstr converts numbers into strings
putint calls both functions to print integers
```

If you look carefully at the list of numbers from the output, you will see that they are written in binary, hexadecimal, and decimal number systems. You will also notice that their place values are lined up by prefixing them with a minimum number of '0' characters. Obviously, it works, but why does it work at all and why does it look so complicated?

## Analysis of intstr function

The intstr function is one of the best functions I have ever written. However, knowing how it works requires a little bit of understanding of how radix conversion works in computers. Knowing how the conversion works requires knowing how numbers are repesented in hardware. In the output of the above program, the same number was printed 3 times on each line. First, it was printed in base two(binary), second, it was printed in base sixteen(hexadecimal), and finally, it was printed in base ten(decimal). If this sounds like greek to you, that's because it literally is. Each base has a greek name. However, you may have noticed this part:

```
00110000 30 048 0
00110001 31 049 1
00110010 32 050 2
00110011 33 051 3
00110100 34 052 4
00110101 35 053 5
00110110 36 054 6
00110111 37 055 7
00111000 38 056 8
00111001 39 057 9
```

As it turns out, the fourth column are the actual ASCII characters represented by that number. The intstr function has to divide the integer we pass by the base or radix and then save the digits into the string. Let us take a look at what the code of intstr is doing.

Imagine we have a integer variable named i. The i variable is equal to 1987. In order for us to turn this into a string, we define an array with space for some characters representing digits. For now let us represent these with question marks because we don't know what they are yet.

????

We assign a char pointer named s which points to the rightmost question mark.

Because i is 1987 we have to extract the digits from it in some way. This is where division is used. First, we get the remainder of division by ten because radix is currently 10.

```
*s=i%radix; /*get remainder of division by ten*/
i/=radix;   /*divide i by ten*/
if(*s<10)
{*s+='0';}  /*convert digits 0 to 9 to the ASCII character for that digit. Literally this adds forty-eight*/
```

By repeating this process, the i value will reach zero eventually and the array will be filled with digits.

array=???? i=1987 =the beginning
array=???7 i=198
array=??87 i=19
array=?987 i=1
array=1987 i=0    =the ending

The process works for any base, but it simplified only to handle decimal numbers in the example I just used. The intstr function handles this process for any base from two to thirty-six. When digits are higher than 9, capital letters of the alphabet are used. This is digits work in higher bases. At base 36 we would even need to use the letter Z.

My intstr function also has a double condition which keeps it going even if i is already 0 until the minimum number of digits are extracted.

## Why do it the hard way?

I admit that a function like intstr is a bit complex for beginners to handle. In fact you are probably angry at me for showing you such complex math at the beginning of a book, but the difference between me and other authors on the C programming language is that they will usually not cover this topic at all. They expect you to use printf to display your numbers all the time.

The purpose is showing what a programmer has to do in order for the standard library to even have the ability to print numbers. Obviously, someone had to write the printf function and its format specifiers of %o, %d and %X, but you know what it can't do? It can't print things in base 2. My function can print integers in base 2 to 36 but printf can only do base 8, 10, and 16.

But the larger reason I am teaching this is because when an operating system is first written, there is no standard library. Unless the programmer knows how to convert by repeated division and storing the digits as characters, they can't print integers. If they can't print integers, they can't know what the value of any of their variables are and it becomes impossible to fix bugs.

But despite the time I spend explaining the basics of the intstr function, I was secretly doing something else that you might now have noticed. I was building a hierarchy and a dependency chain of functions. Look at the source of the putint function:

```
void putint(unsigned int i)
{
 putstr(intstr(i));
}
```

The putint function is extremely simple. It first converts the integer variable passed to intstr into a string. Because intstr returns a char pointer, then passing a number get transformed into usable input.

This means that:

```
putstr(intstr(1987));
```

Becomes:

```
putstr("1987");
```

This trick allows us to print numbers with the putstr function even though it was only decided to print character array strings. By changing the radix or int_width variables, we can choose any radix and the minimum number of digits we want displayed.

And with the ability to print any string or number, our output library is already created using 3 functions: putstr, intstr, and putint. Obviously, things are getting a little complex and it is time to take a step back for a greater understanding of loops and conditionals. But because each program will require the use of the functions already introduced, it was mandatory to include them first, even if you probably don't fully understand them.