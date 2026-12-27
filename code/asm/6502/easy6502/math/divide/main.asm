;Fake Multiplication for the 6502 Processor

;load and store two numbers to be multiplied into
;addresses 0 and 1

LDA #$40 ;first number (num0) divident
STA $00
LDA #$0A ;second number (num1) divisor
STA $01

LDX $00
LDY $01


fake_div:
LDA #$00
STA $10 ;address to store quotient
STA $11 ;address to store remainder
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

LDA $00  ;load divisor
AND #$80 ;AND to isolate sign bit
CMP #$80 ;compare to set sign bit
BNE skip_or ;if sign is not equal to 1

or ebx,1     ;store a 1 in low bit of ebx based on sign
skip_or:
shl edi,1

;skip subtraction if ebx is below esi
cmp ebx,esi
jb skip_sub 
sub ebx,esi
or eax,1
skip_sub:

shl ecx,1
jmp fake_div_sub_loop
fake_div_sub_loop_end:

;send results to correct registers and clean up
mov edi,eax ;copy quotient to edi
mov esi,ebx ;copy remainder to esi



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
