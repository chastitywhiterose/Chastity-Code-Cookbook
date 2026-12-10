#include <windows.h>
HANDLE stdout; /*used to store standard output handle*/
#include "win-chastelib.h"
int main(int argc, char **argv)
{
 int x=1;
 stdout=GetStdHandle(STD_OUTPUT_HANDLE);
 while(x!=argc)
 {
  putstr(argv[x]);
  putstr("\n");
  x++;
 }
 return 0;
}

/* print all command line arguments on a separate line */

