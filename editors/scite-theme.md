# How to Customize Scite Text Editor

Changing colors is easy. Just copy all the settings from the global file and then modify the hex codes of the colors you want.

global config file:

/usr/share/scite/SciTEGlobal.properties

user config file:

~/.SciTEUser.properties

# example theme

```
# C comments /* */
colour.code.comment.box=fore:#FFFF00
#C++ // comments
colour.code.comment.line=fore:#FFFF00 
# Doxygen or Javadoc comments /** */
colour.code.comment.doc=fore:#FFFF00

colour.number=fore:#00FF00
colour.keyword=fore:#00FFFF
colour.string=fore:#FF00FF
colour.char=fore:#FF00FF
colour.operator=fore:#0000FF
colour.preproc=fore:#FF0000
colour.error=fore:#FFFF00,back:#FF0000

# Global default styles for all languages
# Default
style.*.32=fore:#FFFFFF,back:#000000 #default color main
# Line number
style.*.33=fore:#FFFFFF,back:#000000
# Brace highlight
style.*.34=back:#FFFFFF,back:#000000
# Brace incomplete highlight
style.*.35=back:#FFFFFF,back:#000000
# Control characters
style.*.36=
# Indentation guides
style.*.37=fore:#C0C0C0,back:#FFFFFF

#cursor
caret.fore=#FFFFFF

```
