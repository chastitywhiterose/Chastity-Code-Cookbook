;Fake Division for the 6502 Processor

;load and store two numbers to be multiplied into
;addresses 0 and 1

LDA #$40 ;first number (num0) dividend
STA $00
STA $FF  ;store a backup copy of divident
LDA #$0A ;second number (num1) divisor
STA $01

LDX $00
LDY $01

fake_div:
LDA #$00
STA $10 ;address to store temp quotient
STA $11 ;address to store temp remainder
LDA #$01
STA $02 ;used only as loop counter

LDA $01 ;load A with num1 (divisor)
CMP #$00 ;compare num1 with Zero
BEQ fake_div_sub_loop_end ;div by 0 invalid

fake_div_sub_loop:
LDA $02 ;load loop counter
CMP #$00 ;compare loop counter with Zero
BEQ fake_div_sub_loop_end ;end loop if counter zero

ASL $10  ;shift temp quotient left directly
ASL $11  ;shift temp remainder left directly

LDA $00  ;load dividend
AND #$80 ;AND to isolate sign bit
CMP #$80 ;compare to set sign bit
BNE skip_or ;if sign is not equal to 1
LDA $11  ;load temp remainder
ORA #$01 ;bitwise or the remainder with 1
STA $11  ;and store it back in the memory
skip_or:
ASL $00  ;shift left dividend

;the following section is important and complex
;load the temp remainder and subtract divisor
;if the Carry Flag is clear after the SBC
;then we don't store the result of subtraction
;and don't mark a 1 bit in the quotient either

;set carry flag for correct subtraction without borrow
SEC
LDA $11  ;load temp remainder
SBC $01  ;subtract divisor from A (remainder)
;Branch if Carry Clear is also Branch if A is Less than compared value
BCC skip_sub ;skip storing the subtraction
STA $11  ;store the subtraction result ONLY if successful
LDA $10  ;load temp quotient
ORA #$01 ;bitwise or the quotient with 1
STA $10  ;and store it back in the memory
skip_sub:

ASL $02  ;shift left loop counter

jmp fake_div_sub_loop
fake_div_sub_loop_end:

;send results to correct registers and clean up
;mov edi,eax ;copy quotient to edi
;mov esi,ebx ;copy remainder to esi

LDA $FF ;copy original dividend to A
LDX $10 ;copy quotient to X
LDY $11 ;copy remainder to Y

;In my test case, I have confirmed the division is correct
;dividend #$40 is 64 decimal
;divisor #$0A is 10 decimal
;X result is quotient of 6
;Y result is remainder of 4

;I also tried changing the numbers to several other things
;and results were always correct for an unsigned division

;This is a 6502 source file for Easy6502 by skilldrick
;https://skilldrick.github.io/easy6502/

;This same tool is also available here:
;https://tony-cruise.github.io/6502Simulator.html
