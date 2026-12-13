/*
chastity font SDL2 surface version

SDL surfaces are easy to work with and this was the original way I implemented my own text writing library.
There is an incomplete version that uses an SDL renderer but offers no advantages over this one.

This header specifically deals with a custom built font where each character is 8x8 pixels in size.
The image file it is loaded from is 128x128 pixels with 16 characters on each row.
This makes the image a perfect square and also makes the math easier. Therefore, although these functions share the same names
as the 95 character font library, they have been rewritten and are not compatible.

*/


/*
chastelib font structure

In is version of my SDL2 font extension, a surface is used as an image which contains the printable characters.
The data in it will be loaded by another function from an image file.
*/
struct chaste_font
{
 int char_width; /*width of a character*/
 int char_height; /*height of a character*/
 int char_scale; /*multiplier of original character size used in relevant functions*/
 SDL_Surface *surface; /*the surface of the image of loaded font*/
 int color; /*color which is used only by certain functions*/
};

/*global font that will be reused many times*/
struct chaste_font main_font;

/*
A function to load a font and return a structure with the needed data to draw later.
This version loads the image data from a BMP file using the SDL_LoadBMP function native to SDL.
*/
struct chaste_font chaste_font_load(char *s)
{
 struct chaste_font new_font;
 SDL_Surface *temp_surface;
 printf("Loading font: %s\n",s);

 /*load bitmap to temporary surface*/
 temp_surface=SDL_LoadBMP(s);

 /*convert to same surface as screen for faster blitting*/
 new_font.surface=SDL_ConvertSurface(temp_surface, surface->format, 0);
 
 /*free the temp surface*/
 SDL_FreeSurface(temp_surface); 

 if(new_font.surface==NULL){printf( "SDL could not load image! SDL_Error: %s\n",SDL_GetError());return new_font;}

 /*
  by default,font height is detected by original image height
  but the font width is the width of the image divided by 95
  because there are exactly 95 characters in the font format that I created.
 */
 new_font.char_width=new_font.surface->w/95; /*there are 95 characters in my font files*/
 new_font.char_height=new_font.surface->h;

 if(new_font.char_height==0)
 {
  printf("Something went horribly wrong loading the font from file:\n%s\n",s);
 }
 else
 {
  /*printf("Font loaded correctly\n");*/
  printf("Size of each character in loaded font is %d,%d\n",new_font.char_width,new_font.char_height);
  new_font.char_scale=1;
  printf("Character scale initialized to %d\n\n",new_font.char_scale);
  new_font.color=0xFFFFFF;
 }

 return new_font;
}









/*
A function to load a font and return a structure with the needed data to draw later.
This version loads the image data from a PBM file using the SDL_LoadPBM function.
I wrote the SDL_LoadPBM function precisely because I wanted to use an open file format
that was not associated with Microsoft.
*/
struct chaste_font chaste_font_load_pbm(char *s)
{
 struct chaste_font new_font;
 printf("Loading font: %s\n",s);

 /*load bitmap from a Portable Bitmap file*/
 new_font.surface=SDL_LoadPBM(s);

 if(new_font.surface==NULL){printf( "SDL could not load image! SDL_Error: %s\n",SDL_GetError());return new_font;}

 /*
this section sets the width and height of a single character based on the width and height of the image loaded
therefore, my 128x128 image font which has 16 characters per row will set the width and height of a character to 8
because 128/16==8
 */
 new_font.char_width=new_font.surface->w/16; /*there are 16 characters per row in source image*/
 new_font.char_height=new_font.surface->h/16; /* and 16 chars per column*/

 if(new_font.char_height==0)
 {
  printf("Something went horribly wrong loading the font from file:\n%s\n",s);
 }
 else
 {
  /*printf("Font loaded correctly\n");*/
  printf("Size of each character in loaded font is %d,%d\n",new_font.char_width,new_font.char_height);
  new_font.char_scale=1;
  printf("Character scale initialized to %d\n",new_font.char_scale);
  new_font.color=0xFFFFFF;
  printf("Default text color is %06X\n\n",new_font.color);
 }

 return new_font;
}




/*global variables to control the cursor in the putchar function*/
int cursor_x=0,cursor_y=0;
int line_spacing_pixels=1; /*optionally space lines of text by this many pixels*/
int cursor_left=0;
int cursor_top=0;

/*
This function is designed to print a single character to the current surface of the main window
This means that it can be called repeatedly to write entire strings of text.
This version copies the characters with direct blitting.
This means that the color cannot be modified by the program
and will be white text on a black background at all times.
*/

int sdl_putchar_blit(char c)
{
 int x,y; /*used as coordinates for source image to blit from*/
 int error=0; /*used only for error checking*/
 SDL_Rect rect_source,rect_dest;

  /*
  in the special case of a newline, the cursor is updated to the next line
  but no character is printed.
  */
  if(c=='\n')
  {
   cursor_x=cursor_left;
   cursor_y+=main_font.char_height*main_font.char_scale;
   cursor_y+=line_spacing_pixels; /*add space between lines for readability*/
  }
  else
  {
   /*16 chars in each row and column determines the math*/
   x=(c%16)*main_font.char_width;  /*the x position of where this char is stored in the font source bitmap*/
   y=(c/16)*main_font.char_height; /*the y position of where this char is stored in the font source bitmap*/

   rect_source.x=x;
   rect_source.y=y;
   rect_source.w=main_font.char_width;
   rect_source.h=main_font.char_height;

   rect_dest.x=cursor_x;
   rect_dest.y=cursor_y;
   rect_dest.w=main_font.char_width*main_font.char_scale;
   rect_dest.h=main_font.char_height*main_font.char_scale;

   /*copy the character to the screen (including scale of character)*/
   error=SDL_BlitScaled(main_font.surface,&rect_source,surface,&rect_dest);
   if(error){printf("Error: %s\n",SDL_GetError());}
   
   /*
   copy the character directly but ignore scale
   this will result in the tiny character from the source font
   and is only intended as a joke
   */
   /*error=SDL_BlitSurface(main_font.surface,&rect_source,surface,&rect_dest);
   if(error){printf("Error: %s\n",SDL_GetError());}*/

   cursor_x+=main_font.char_width*main_font.char_scale;
  }

 return c;
}

/*
This function is designed to print a single character to the current surface of the main window
This means that it can be called repeatedly to write entire strings of text
This uses direct pixel access instead of blitting functions to handle scaling.
This was originally written for SDL1 because it does not have a function for blitting and scaling.

However, this direct access lets me customize the color of the drawn text.
It is a slight performance drop for the purpose of making things beautiful.
*/

int sdl_putchar_pixel(char c) /*direct pixel access edition for SDL2*/
{
 int x,y; /*used as coordinates for source image to blit from*/

 Uint32 *ssp; /*ssp is short for Source Surface Pointer*/
 Uint32 *dsp; /*dsp is short for Destination Surface Pointer*/
 int source_surface_width;
 int sx,sy,sx2,sy2,dx,dy; /*x,y coordinates for both source and destination*/
 Uint32 pixel;
 /*Uint8 r,g,b;*/

 SDL_Rect rect_source,rect_dest;

 /*set the source surface pointer to the source bitmap font*/
 ssp=(Uint32*)main_font.surface->pixels;
 dsp=(Uint32*)surface->pixels;

 /*get the width of the source surface for indexing later*/
 source_surface_width=main_font.surface->w;


  /*
  in the special case of a newline, the cursor is updated to the next line
  but no character is printed.
  */
  if(c=='\n')
  {
   cursor_x=cursor_left;
   cursor_y+=main_font.char_height*main_font.char_scale;
   cursor_y+=line_spacing_pixels; /*add space between lines for readability*/
  }
  else
  {
   /*16 chars in each row and column determines the math*/
   x=(c%16)*main_font.char_width;  /*the x position of where this char is stored in the font source bitmap*/
   y=(c/16)*main_font.char_height; /*the y position of where this char is stored in the font source bitmap*/

   rect_source.x=x;
   rect_source.y=y;
   rect_source.w=main_font.char_width;
   rect_source.h=main_font.char_height;

   rect_dest.x=cursor_x;
   rect_dest.y=cursor_y;
   rect_dest.w=main_font.char_scale;
   rect_dest.h=main_font.char_scale;

   /*Now for the ultra complicated stuff that only Chastity can read and understand!*/
   sx2=rect_source.x+rect_source.w;
   sy2=rect_source.y+rect_source.h;
   
   dx=rect_dest.x;
   dy=rect_dest.y;
   
   sy=rect_source.y;
   while(sy<sy2)
   {
    dx=rect_dest.x;
    sx=rect_source.x;
    while(sx<sx2)
    {
     pixel=ssp[sx+sy*source_surface_width]; /*get pixel from source image*/
     /*printf("pixel=%X\n",pixel);*/
 
     if(pixel) /*draw conditionally based on source pixel*/
     {
      int tx,ty,tx2,ty2; /*temp variables only for the square*/
      ty2=dy+main_font.char_scale;
      
      /*draw a square of width/height equal to scale*/      
      ty=dy;
      while(ty<ty2)
      {
       tx=dx;
       tx2=dx+main_font.char_scale;
       while(tx<tx2)
       {
        dsp[tx+ty*width]=main_font.color;
        tx++;
       }
       ty++;
      }
      /*end of rectangle*/
     }
     sx++;
     dx+=main_font.char_scale;
    }
    sy++;
    dy+=main_font.char_scale;
   }
   /*End of really complicated section*/

   cursor_x+=main_font.char_width*main_font.char_scale;
  }

 return c;
}

/*
frames per second is global so that different animations can change the speed
*/
int fps=60; /*frames per second*/

/*
a function which calls another putchar function to render a character
but does a clever timing delay.
*/
int sdl_putchar_slow(char c)
{
 int sdl_time,sdl_time1; /*define the timing integers*/
 int delay=1000/fps;
 
 sdl_time = SDL_GetTicks(); /*get the current time in milliseconds*/
 sdl_time1 = sdl_time+delay; /*make copy of time with delay added*/
 
 sdl_putchar_pixel(c);
 SDL_UpdateWindowSurface(window); /*update window to show the results*/
 
 /*time loop used to slow the game down so users can see it*/
 while(sdl_time<sdl_time1)
 {
  sdl_time=SDL_GetTicks();
 }
 
  /*
  loop to capture and process input that happens
  this allows the user to stop the program at any time
  by clicking the X on the window or pressing q.
  */
  while(SDL_PollEvent(&e))
  {
   if(e.type == SDL_QUIT){exit(0);}

   /*use Escape as a key that can also end this loop*/
   if(e.type == SDL_KEYUP)
   {
    if(e.key.keysym.sym==SDLK_ESCAPE){exit(0);}
   }

   if(e.type == SDL_KEYDOWN /*&& e.key.repeat==0*/)
   {
    int key=e.key.keysym.sym;
    switch(key)
    {
     /*use q as a key that can also end this loop*/
     case SDLK_q:
      exit(0);
     break;
    }
   }
  }
  
 
 return c;
}

int (*sdl_putchar)(char )=sdl_putchar_pixel;

/*
 This function is the SDL equivalent of my putstring function.
 Besides writing the text to an SDL window, it still writes it to the terminal
 This way I can always read it from the terminal and debug if necessary.
*/

int sdl_putstring(const char *s)
{
 int count=0;                    /*used to calcular how many bytes will be written*/
 const char *p=s;                /*pointer used to find terminating zero of string*/
 while(*p)
 {
  sdl_putchar(*p); /*print this character to the SDL window using a function I wrote*/
  p++;             /*increment the pointer*/
 } 
 count=p-s;                      /*count is the difference of pointers p and s*/
 fwrite(s,1,count,stdout);       /*https://cppreference.com/w/c/io/fwrite.html*/
 return count;                   /*return how many bytes were written*/
}

/*
A function to clear the screen and reset the cursor to the top left
This makes sense because the Linux clear command does the same thing
*/

void sdl_clear()
{
 cursor_x=cursor_left;cursor_y=cursor_top;
 SDL_FillRect(surface,NULL,0x000000);
 
 /*
 these next lines use escape sequences to also clear the terminal
 and reset the terminal cursor so it matches the SDL cursor by this library
*/
 putstring("\x1B[2J"); /*clear the terminal with an escape sequence*/
 putstring("\x1B[H"); /*reset terminal cursor to home*/
}

/*
roll SDL surface pixels up by 1 pixel row
pixels on top row become the pixels on the bottom row
*/
void SDL_roll_up()
{
 int width,height;
 int i=0,x=0,y=0;
 uint32_t t;
 Uint32 *p; /*pointer to Surface Pointer*/
 
 /*set the pointer to the pixels of main screen surface*/
 p=(Uint32*)surface->pixels;
 /*and get the width and height of this surface*/
 width=surface->w;
 height=surface->h;
 
 while(x<width)
 {
  i=x;
  t=p[i];
  y=0;
  while(y<height-1)
  {
   p[i]=p[i+width]; i+=width;
   y++;
  }
  p[i]=t; /*use this to make top pixels reappear at bottom*/
  x++;
 }
}


/*
scroll SDL surface pixels up by 1 pixel row
pixels on bottom row are set to a default color
*/
void SDL_scroll_up()
{
 int width,height;
 int i=0,x=0,y=0;
 Uint32 *p; /*pointer to Surface Pointer*/
 
 /*set the pointer to the pixels of main screen surface*/
 p=(Uint32*)surface->pixels;
 /*and get the width and height of this surface*/
 width=surface->w;
 height=surface->h;
 
 while(x<width)
 {
  i=x;
  y=0;
  while(y<height-1)
  {
   p[i]=p[i+width]; i+=width;
   y++;
  }
  p[i]=0x000000;
  x++;
 }
}



/*
 This function writes a string but wraps the text to always fit the screen.
*/

int sdl_putstring_wrapped(const char *s)
{
 int count=0;     /*used to calcular how many bytes will be written*/
 const char *p=s; /*pointer used to find terminating zero of string*/
 const char *w;   /*pointer used to check length of string for wrapping text*/
 int wx;          /*x position used to see if we need to wrap words*/
 while(*p)
 {
  w=p; /*the wrap pointer is used in a loop to determine if the "word" will fit on the current line*/
  wx=cursor_x; 
  while(*w>=0x21 && *w<=0x7E) /*while the chars in current word are not special character*/
  {
   wx+=main_font.char_width*main_font.char_scale;
   w++;
  }
  /*if the previous loop goes off the right edge of window, wrap to next line*/
  if(wx>=width)
  {
   cursor_x=cursor_left;
   cursor_y+=main_font.char_height*main_font.char_scale;
   cursor_y+=line_spacing_pixels; /*add space between lines for readability*/
   putchar('\n'); /*insert newline to terminal*/
  }
  if(cursor_y+main_font.char_height*main_font.char_scale>=height)
  {
   if(0) /*enable this to erase the screen and start fresh at the top*/
   {
    sdl_clear(); /*call the function that clears the screen and resets the cursor x and y to 0;*/
   }
   else /*scroll everything on the screen up and keep printing on the same page*/
   {
    int x=main_font.char_height*main_font.char_scale; /*how many times to we need to scroll up*/
    while(x>0)
    {
     SDL_scroll_up();
     SDL_UpdateWindowSurface(window); /*update window to show the results*/
     x--;
    }

   /*
   fix the x and y cursor coordinates to keep printing from the bottom
   this allows for infinite smooth animations of typing
   */    
   cursor_x=cursor_left;
   cursor_y-=main_font.char_height*main_font.char_scale;
   cursor_y-=line_spacing_pixels; /*subtract for line space between lines for readability*/
    
   }
  }
  sdl_putchar(*p); /*print this character to the SDL window using a function I wrote*/
  putchar(*p);     /*print to stdout with libc putchar*/
  p++;             /*increment the pointer*/
 }
 count=p-s;                      /*count is the difference of pointers p and s*/
 return count;                   /*return how many bytes were written*/
}



/*
 a function with a loop which will only end if we click the X or press escape
 This function serve as a useful way to keep the SDL Window on the screen
 so I can see the text of I have drawn to it.
 It is also something I can copy paste into larger input loops.
*/

void sdl_wait_escape()
{
 int loop=1;
 while(loop)
 {
  while(SDL_PollEvent(&e))
  {
   if(e.type == SDL_QUIT){loop=0;}
   if(e.type == SDL_KEYUP)
   {
    if(e.key.keysym.sym==SDLK_ESCAPE){loop=0;}
   }
   if(e.type == SDL_KEYDOWN /*&& e.key.repeat==0*/)
   {
    if(e.key.keysym.sym==SDLK_q){loop=0;}
   }
  }
 }
}
