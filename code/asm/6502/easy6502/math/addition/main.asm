;load the 3 main registers (A,X,Y) with immediate values
;the first 3 odd primes 3, 5, and 7 as hexadecimal constants

LDA #$03
LDX #$05
LDY #$07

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

;next clear the carry flag
;so future addition is correct
CLC

;Add each of these memory locations to A Register
ADC $00
ADC $01
ADC $02

;The end result should be A=$0F which is 15 decimal
;because 3+5+7=15

;This is a 6502 source file for Easy6502 by skilldrick
;https://skilldrick.github.io/easy6502/

;This same tool is also available here:
;https://tony-cruise.github.io/6502Simulator.html
