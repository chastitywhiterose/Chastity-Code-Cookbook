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










<https://learn.microsoft.com/en-us/windows/console/getstdhandle>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-writefile>  
<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-readfile>  
<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-createfilea>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-setfilepointer>  

64 bit ex function for setting the file pointer

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-setfilepointerex>  

<https://learn.microsoft.com/en-us/windows/win32/api/handleapi/nf-handleapi-closehandle>  