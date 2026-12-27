;Fake Multiplication for the 6502 Processor

;load and store two numbers to be multiplied into
;addresses 0 and 1

LDA #$06 ;first number (num0)
STA $00
LDA #$07 ;second number (num1)
STA $01

LDX $00
LDY $01


fake_mul:
LDA #$00 ;load A with Zero
STA $02 ;save A in temp location for eventual result
fake_mul_add_loop:
LDA $01  ;load num1
CMP #$00 ;compare num1 with Zero
BEQ fake_mul_add_loop_end ;branch to end if num1 equals 0
AND #$01 ;and num1 with 1 to test lower bit
CMP #$01 ;compare A with 1 to see if we should add num0 to result
BNE skip_add ;if not equal 1, skip adding num0 for this loop

CLC ;clear the carry flag before addition
LDA $02 ;load temp
ADC $00 ;add destination to A
STA $02 ;store in temp

skip_add:
ASL $0 ;shift num0 left directly
LSR $1 ;shift num1 right directly

JMP fake_mul_add_loop
fake_mul_add_loop_end:
LDA $02

;Result in A register should be hex 2A which is 42 decimal
;42 is 6 times 7 and is the answer to the universe

;This is a 6502 source file for Easy6502 by skilldrick
;https://skilldrick.github.io/easy6502/

;This same tool is also available here:
;https://tony-cruise.github.io/6502Simulator.html
