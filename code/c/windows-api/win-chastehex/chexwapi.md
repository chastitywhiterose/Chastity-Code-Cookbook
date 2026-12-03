# chastehex Windows API version in C

Chastehex is no doubt one of my favorite programs that I wrote. The Assembly versions are the smallest and fastest. Nonetheless, I have constantly updated the C versions of the program because portability is what C is best at.

Although the standard C library edition is the most portable, I have also created a separate version that uses ONLY Windows API functions instead of the standard C library. This means that it only works on Windows, but the speed increase is quite noticeable.

The real point of this is to understand the Windows API as a purely academic exercise.

<https://learn.microsoft.com/en-us/windows/console/getstdhandle>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-writefile>  
<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-readfile>  
<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-createfilea>  

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-setfilepointer>  

64 bit ex function for setting the file pointer

<https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-setfilepointerex>  

<https://learn.microsoft.com/en-us/windows/win32/api/handleapi/nf-handleapi-closehandle>  