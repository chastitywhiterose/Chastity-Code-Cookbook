# Answer to writing text without printf in C language.

Writing strings of text without using the printf function happens to be one of the things I specialize in. The following is my usual approach to it with a function I have written that makes use of fwrite. This is not the only way but it is the way that makes use of pointer arithmetic and the fact that strings are zero terminated in C.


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

int main(int argc, char *argv[])
{
 putstring("Hello World!\n");
 putstring("The putstring function can print any string!\n");
 putstring("First it counts how many characters there are\n");
 putstring("Then calls the fwrite function to write them all!\n");
 return 0;
}
```

As it turns out, Quora does not support markdown but the key combination of Ctrl+Shift+K while selecting text makes it into a code block so I can have a properly formatted answer.

I posted this answer here:

<https://www.quora.com/How-can-I-write-without-the-use-of-printf-in-C-language/answer/Chastity-Rose-4>
