#include <windows.h>
HANDLE stdout; /*used to store standard output handle*/
#include "win-chastelib.h"

char *argbeg=0; /*argument beginning*/
char *argend=0; /*argument ending*/
char argsnull[]="No more arguments!";

char *getarg()
{
 char *s=argbeg;
 char *p=0;
 if(s==0) /*first time use WinAPI function to get the command line.*/
 {
  s=GetCommandLineA();
  p=s;            /*pointer used to find terminating zero of string*/
  while(*p){p++;} /*loop until zero found and immediately exit*/
  argbeg=s;       /*set s to where the string starts*/
  argend=p;       /*save location where argument string ends*/
  /*self call this function to delete useless args*/
  s=getarg();
  s=getarg();
 }
 else if(argbeg==argend) /*if end of args has been reached, exit predictably.*/
 {
  return argsnull;
 }
 /*special case for double quoted arguments*/
 else if(*s=='"')
 {
  s++;
  p=s;
  while(*p!='"' && p!=argend)
  {
   p++;
  }
  *p=0; /*terminate this string with zero*/
  if(p==argend)
  {
   argbeg=argend;
   return s;
  }
  p++;
  /*skip past all spaces*/
  while(*p==' ' && p!=argend){p++;}
  argbeg=p;
 }
 else
 {
  p=s;
  /*skip past all non spaces*/
  while(*p!=' ' && p!=argend){p++;}
  *p=0; /*terminate this string with zero*/
  if(p==argend)
  {
   argbeg=argend;
   return s;
  }
  p++;
  /*skip past all spaces*/
  while(*p==' ' && p!=argend){p++;}
  /*assign this place as next argbeg*/
  argbeg=p;
 }
 return s;
}

int main(int argc, char **argv)
{
 char *s;
 int x=1;
 stdout=GetStdHandle(STD_OUTPUT_HANDLE);

 putstr("arguments from C main function:\n\n");
 while(x!=argc)
 {
  putstr(argv[x]);
  putstr("\n");
  x++;
 }
 
 putstr("\narguments from GetCommandLineA function:\n\n");
 s=getarg();

 x=0;
 while(s!=argsnull)
 {
  putstr(s);
  putstr("\n");
  s=getarg();
  x++;
 }
 
 return 0;
}
