;load the 3 main registers (A,X,Y) with immediate values
;A will be the largest number to subtract from

LDA #$0F
LDX #$07
LDY #$05

;store each of these to memory addresses
;addresses 0, 1, and 2, or zero page RAM

STA $00
STX $01
STY $02

;Load A Register (Accumulator) with Zero
;Same for X and Y registers just for fun
LDA #$00
LDX #$00
LDY #$00

;next set the carry flag
;so future subtraction is correct
SEC

;Load the first number then subtract the other two numbers
LDA $00
SBC $01
SBC $02

;The end result should be A=$03
;because decimal 15-7-5=3

;This is a 6502 source file for Easy6502 by skilldrick
;https://skilldrick.github.io/easy6502/

;This same tool is also available here:
;https://tony-cruise.github.io/6502Simulator.html
