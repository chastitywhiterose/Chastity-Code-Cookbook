/*
This is the Windows  C version of chastehex upon which the Assembly versions were based.
*/

#include <windows.h>
void* stdout; /*used to store standard output handle*/
#include "win-chastelib.h"

void* fp; /*file pointer*/
char bytes[17]; /*the byte buffer for hex and text dumping*/
unsigned long int count=1; /*keeps track of how many bytes were read during each row*/

/*outputs the ASCII text to the right of the hex field*/
void textdump()
{
 unsigned int a,x=0;

 x=count;
 while(x<0x10)
 {
  putstr("   ");
  x++;
 }

 x=0;
 while(x<count)
 {
  a=bytes[x];
  if( a < 0x20 || a > 0x7E ){a='.';bytes[x]=a;}
  x++;
 }
 bytes[x]=0;

 putstr(bytes);
}

/*outputs up to 16 bytes on each row in hexadecimal*/

void hexdump()
{
 unsigned int x,address=0;
 x=0;
 ReadFile(fp,bytes,16,&count,NULL);
 while(count)
 {
  int_width=8;
  putint(address);
  putstr(" ");

  int_width=2;
  x=0;
  while(x<count)
  {
   putint(bytes[x]&0xFF);
   putstr(" ");
   x++;
  }
  textdump();
  putstr("\n");

  address+=count;
  ReadFile(fp,bytes,16,&count,NULL);
 }
 putstr("EOF\n");
}

int main(int argc, char *argv[])
{
 int argx,x,c;
 
 
 
 stdout=GetStdHandle(-11);
   
 radix=0x10; /*set radix for integer output*/
 int_width=1; /*set default integer width*/

 if(argc==1)
 {
  putstr
  (
   "Welcome to chastehex! The tool for reading and writing bytes of a file!\n\n"
   "To hexdump an entire file:\n\n\tchastehex file\n\n"
   "To read a single byte at an address:\n\n\tchastehex file address\n\n"
   "To write a single byte at an address:\n\n\tchastehex file address value\n\n"
  );
  return 0;
 }

 if(argc>1)
 {
/*  fp=fopen(argv[1],"rb+");*/
  fp=CreateFile(argv[1],GENERIC_ALL,FILE_SHARE_READ,NULL,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,NULL);
  if(fp==INVALID_HANDLE_VALUE)
  {
   putstr(argv[1]);
   putstr("\nFailed to open file\n");
   putstr("error code: ");
   putint(GetLastError());
   return 1;
  }
  else
  {
   putstr(argv[1]);
   putstr("\n");
  }
 }

 if(argc==2)
 {
  hexdump(); /*hex dump only if filename given*/
 }

 if(argc>2)
 {
  x=strint(argv[2]); /*extract a number from the argument string after the filename*/
  SetFilePointer(fp,x,NULL,SEEK_SET);
 }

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
   putint(c);
   putstr("\n");
   WriteFile(fp,&c,1,0,0);
   /*fputc(c,fp);*/
   x++;
   argx++;
  }
 }
 
 CloseHandle(fp);
 return 0;
}

/* gcc -Wall -ansi -pedantic main.c -o chastehex */
