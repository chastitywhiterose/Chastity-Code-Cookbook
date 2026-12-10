#include <windows.h>
HANDLE stdout; /*used to store standard output handle*/
#include "win-chastelib.h"

char *argbeg=0; /*argument beginning*/
char *argend=0; /*argument ending*/

char *getarg()
{
 char *s=argbeg;
 char *p=0;
 if(s==0)
 {
  s=GetCommandLineA();
  p=s;            /*pointer used to find terminating zero of string*/
  while(*p){p++;} /*loop until zero found and immediately exit*/
  argend=p;       /*save location where argument string ends*/
 }
 return s;
}


int main(int argc, char **argv)
{
 char *s;
 int x=1;
 stdout=GetStdHandle(STD_OUTPUT_HANDLE);
 putstr("arguments from C main function\n");
 while(x!=argc)
 {
  putstr(argv[x]);
  putstr("\n");
  x++;
 }
 
 putstr("arguments from GetCommandLineA function\n");
 s=getarg();
 putstr(s);
 putstr("\n");

 s=getarg();
 putstr(s);
 putstr("\n");


 
 return 0;
}

/* print all command line arguments on a separate line */

