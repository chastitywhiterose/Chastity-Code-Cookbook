# chastehex Windows API version in C

Chastehex is no doubt one of my favorite programs that I wrote. The Assembly versions are the smallest and fastest. Nonetheless, I have constantly updated the C versions of the program because portability is what C is best at.

Although the standard C library edition is the most portable, I have also created a separate version that uses ONLY Windows API functions instead of the standard C library. This means that it only works on Windows, but the speed increase is quite noticeable.

The real point of this is to understand the console and file functions of Windows API as a purely academic exercise.

The following is my detailed snippets of how the Win API functions are used. The first step is to include the windows.h header file. All functions are referenced in this file or other subfiles it includes.

```
#include <windows.h>
```

Next it is necessary to define an stdout void pointer and include my own chastelib header file specifically built for Windows.

```
void* stdout; /*used to store standard output handle*/
#include "win-chastelib.h"
```

The next step is to set the stdout pointer to the console with the GetStdHandle function.

```
stdout=GetStdHandle(-11);
```

This line assigns the standard output of the current console to a void pointer called stdout. This is not the same as the stdout from stdio.h because I did not include that standard header for the Windows version. The GetStdHandle only needs to be called once near the beginning of the main function because the pointer returned will be valid as long as the program continues.

Writefile is used throughout the whole program. Most of this is indirectly through the putstr function that automatically calculates length before printing.

```
fp=CreateFile(argv[1],GENERIC_ALL,FILE_SHARE_READ,NULL,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,NULL);
```

The fp pointer is also a void pointer and the CreateFile call is used to open an existing file. Putstr statments will print information indicating whether the file was opened or there was a failure.

```
ReadFile(fp,bytes,16,&count,NULL);
```

The ReadFile call is used multiple times. The above is just one case where it is used to get a row of hexadecimal up to 16 bytes.

```
 if(argc>2)
 {
  /*extract a number from the argument string after the filename*/
  x=strint(argv[2]);
  /*seek to the address given in argument*/
  SetFilePointer(fp,x,NULL,SEEK_SET);
 }
```

If there are more than 2 arguments, the program will extract a number from the argument after the filename to be used as an offset or address to seek to. This will be used either to read 1 byte at this location, or if more arguments are given beyond it, it will instead write starting at this address.

# chastehex read mode

```
 /*read a byte at address of second arg*/
 if(argc==3)
 {
  ReadFile(fp,bytes,1,&count,NULL);
  int_width=8;
  putint(x);
  putstr(" ");
  if(count==0){putstr("EOF");}
  else
  {
   int_width=2;
   putint(bytes[0]);
  }
  putstr("\n");
 }
```

# chastehex write mode

```
 /*any arguments past the address are hex bytes to be written*/
 if(argc>3)
 {
  argx=3;
  while(argx<argc)
  {
   c=strint(argv[argx]);
   int_width=8;
   putint(x);
   putstr(" ");
   int_width=2;
   putint(c&0xFF);
   putstr("\n");
   WriteFile(fp,&c,1,0,0);
   x++;
   argx++;
  }
 }
```

The final function before the program ends is CloseHandle to close the currently open file. Then we return 0 just like any successful C program.

```
CloseHandle(fp);
return 0;
```

# Function Reference

<https://learn.microsoft.com/en-us/windows/console/getstdhandle>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-writefile>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-readfile>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-createfilea>  

<https://learn.microsoft.com/en-us/windows/win32/api/handleapi/nf-handleapi-closehandle>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-setfilepointer>  

Optional 64 bit ex function for setting the file pointer

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-setfilepointerex>  

## Command Line Arguments

<https://learn.microsoft.com/en-us/windows/win32/api/processenv/nf-processenv-getcommandlinea>  


This documentation file, although a useful description, is no substitute for reading and understanding the entire source code. It took me months to write it as good as I have, but I understand every part and can answer questions.
