# Easy 6502

Easy 6502 is an online 6502 simulator with extremely limited capability.
However, it is the fastest way to test my math algorithms in 6502.

<https://skilldrick.github.io/easy6502/>

<https://tony-cruise.github.io/6502Simulator.html>

I have developed short programs that successfully multiply or divide 8-bit numbers using only 6502 instructions. This algorithm was copied from my existing Intel Assembly program examples in the Linux edition of Assembly Arithmetic Algorithms.

<https://leanpub.com/assemblyarithmeticalgorithms-Linux>

 See "Chapter 18: Bitwise Operations for Advanced Nerds" of that book for the original source for Intel machines.

# Multiply with 6502

```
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
```

# Divide with 6502

```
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
```

# Rationale

You might wonder why I went to the trouble to create these multiplication and division algorithms. As it turns out, there are no multiply and divide instructions on the 6502. This is very much like certain brands of RISC-V.

More importantly, the 6502 is often credited for being an ancestor of modern RISC machines because it has a lot less instructions than an Intel or Z80 machine from the same era.

The 6502 was used in the Nintendo Entertainment System and is used today by hobbyists to make homebrew ROMs that work on NES emulators. I haven't gotten that far yet but I am learning all the math for 6502 Assembly so that if I succeed, I will port over chastelib for some small demos.

Learning 6502 has been a particular joy because of how limited it is compared to the Intel language I am used to. All registers and math only works on 8-bits at a time but this does not limit the wonderful games that were made for the NES. Challenging myself through extreme hardware limitations is the same fun I had when DOS programming in the original Assembly Arithmetic Algorithms for DOS.

<https://www.projectqpub.com/books/assembly-arithmetic-algorithms>
