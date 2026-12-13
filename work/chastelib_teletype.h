int teletype_demo_outro()
{
  sdl_clear();  /*clear the screen before we begin writing*/

  cursor_left=main_font.char_scale*8;

  main_font.char_scale=8; 

  putstr("\nTeletype Program\n\n");

  main_font.char_scale=4; 

  putstr("Written by Chastity White Rose\n\n");
  putstr("Using the C programming language and Simple DirectMedia Layer (SDL)\n");

  SDL_UpdateWindowSurface(window); /*update window to show the results*/
  sdl_wait_escape(); /*wait till escape key pressed*/

 return 0;
}

int teletype_demo_intro()
{
  sdl_clear();  /*clear the screen before we begin writing*/

  cursor_left=main_font.char_scale*8;

  main_font.char_scale=8; 

  putstr("\nHow it works:\n\n");

  main_font.char_scale=4; 

  putstr("The foundation for this program was chastelib. You have seen the four functions putstr, intstr, putint, and strint in most of my C and Assembly programs.\n\n");
  putstr("However, there is no reason printing text should be limited only to operating system terminals.\n");
  putstr("By writing my own graphics routines for a font drawing library, it is possible to use my love of text terminals but also turn the text into pictures and videos.\n");

  SDL_UpdateWindowSurface(window); /*update window to show the results*/
  sdl_wait_escape(); /*wait till escape key pressed*/

 return 0;
}


int teletype_demo_galatians()
{
  sdl_clear();  /*clear the screen before we begin writing*/

  cursor_left=main_font.char_scale*8;

  main_font.char_scale=8; 


  putstr("\nGalatians Chapter 3\n\n");

  main_font.char_scale=4; 

  putstr("28 There is neither Jew nor Greek, there is neither slave nor free, there is neither male nor female-for all of you are one in Christ Jesus.\n\n");
  putstr("29 And if you belong to Christ, then you are Abraham's descendants, heirs according to the promise.\n");

  SDL_UpdateWindowSurface(window); /*update window to show the results*/
  sdl_wait_escape(); /*wait till escape key pressed*/

 return 0;
}

/*
most of this function was copied from main.c the core suite for chastelib
However, the idea is that text will be typed to the SDL Window instead of a real terminal.
*/
int teletype_demo_chastelib_count()
{
 int a=0,b;

 cursor_left=main_font.char_scale*8;
 sdl_clear();  /*clear the screen before we begin writing*/

 main_font.char_scale=4;

 radix=16;
 int_width=1;

 /*beg of chastelib count suite*/
 putstr("Official test suite for the C version of chastelib.\n");

 b=strint("100"); /*convert string to an integer*/
 if(strint_errors) /*if there are errors, print some messages and exit the program*/
 {
  putstr("Input string passed to strint function contains errors.\n");
  putstr("Please fix the invalid characters/radix and try again.\n");
  return 0;
 }
 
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
   sdl_putchar(a); /*print this character to the SDL window using a function I wrote*/
   putchar(a);     /*print to stdout with libc putchar*/
  }
  putstr("\n");
  a+=1;
 }
 putstr("Output written with standard fwrite function\n");
 /*end of chastelib count suite*/

  SDL_UpdateWindowSurface(window); /*update window to show the results*/
  sdl_wait_escape(); /*wait till escape key pressed*/

 return 0;
}
