;==============================================================
;  AVR128DB48 — ADC + TEMP SENSOR (Binary / Hex / Decimal / °C)
;==============================================================

.nolist
.include "AVR128DB48def.inc"
.list

; Verification Strategy:
; Rotate the trimpot and observe the ADC readings in binary,
; hexadecimal, decimal, and voltage/temperature. Values should
; change smoothly with trimpot position and conversions must be
; correct.


;==============================================================
;  INITIALIZATION
;==============================================================

start:
	ldi  r16, 0x03              ; Internal 2.5V reference
	sts  VREF_ADC0REF, r16

	cbi  VPORTE_DIR, 3          ; PE3 as input

	ldi  r16, 0x0A              ; ADC prescaler = 64
	sts  ADC0_CTRLC, r16

	ldi  r16, 0x0B              ; AIN11 (ADC0 input)
	sts  ADC0_MUXPOS, r16

	ldi  r16, 0x01              ; Enable ADC0
	sts  ADC0_CTRLA, r16

	sbi  VPORTB_DIR, 0          ; PB0 output
	sbi  VPORTB_OUT, 0

	;---------------- Serial Init ----------------
	ldi  r16, LOW(1667)
	sts  USART3_BAUDL, r16
	ldi  r16, HIGH(1667)
	sts  USART3_BAUDH, r16

	ldi  r16, 0x03              ; 8N1
	sts  USART3_CTRLC, r16

	ldi  r16, 0x40              ; TX enable
	sts  USART3_CTRLB, r16


;==============================================================
;  MAIN LOOP
;==============================================================

main_loop:
	rcall start_convert

	;----- Clear screen -----
	ldi  r16, '|'
	rcall serial_write
	ldi  r16, '-'
	rcall serial_write


	;==========================================================
	;  BINARY OUTPUT
	;==========================================================
	ldi  r16, '0'
	rcall serial_write
	ldi  r16, 'b'
	rcall serial_write

	mov  r20, r19               ; high byte
	rcall binary_display
	mov  r20, r18               ; low byte
	rcall binary_display

	; Newline
	ldi  r16, 0x0D
	rcall serial_write
	ldi  r16, 0x0A
	rcall serial_write


	;==========================================================
	;  HEX OUTPUT
	;==========================================================
	ldi  r16, '0'
	rcall serial_write
	ldi  r16, 'x'
	rcall serial_write

	mov  r20, r19
	rcall hexa_display
	mov  r20, r18
	rcall hexa_display

	; Newline
	ldi  r16, 0x0D
	rcall serial_write
	ldi  r16, 0x0A
	rcall serial_write


	;==========================================================
	;  DECIMAL OUTPUT
	;==========================================================
	mov  fbinH, r19
	mov  fbinL, r18
	rcall decimal_display

	; Newline
	ldi  r16, 0x0D
	rcall serial_write
	ldi  r16, 0x0A
	rcall serial_write


	;==========================================================
	;  CELSIUS CALC (ADC → mV → °C)
	;==========================================================
	mov  mc16uH, r19
	mov  mc16uL, r18

	rcall delay_500ms

	;----- Clear screen -----
	ldi  r16, '|'
	rcall serial_write
	ldi  r16, '-'
	rcall serial_write

	rjmp main_loop


;==============================================================
;  START ADC CONVERSION
;==============================================================

start_convert:
	push r17
	ldi  r17, 0x01
	sts  ADC0_COMMAND, r17

poll_ADC:
	lds  r17, ADC0_INTFLAGS
	sbrs r17, 0                ; wait for RESRDY
	rjmp poll_ADC

	lds  r18, ADC0_RESL        ; low byte
	lds  r19, ADC0_RESH        ; high byte

	pop  r17
	ret


;==============================================================
;  SERIAL WRITE
;==============================================================

serial_write:
	push r17
	sts  USART3_TXDATAL, r16

dreif_check:
	lds  r17, USART3_STATUS
	sbrs r17, 5                ; wait for DREIF = 1
	rjmp dreif_check

	pop  r17
	ret


;==============================================================
;  BINARY DISPLAY (8 BITS)
;==============================================================

binary_display:
	push r21
	ldi  r21, 8

binary_loop:
	sbrc r20, 7
	ldi  r16, '1'
	sbrs r20, 7
	ldi  r16, '0'

	rcall serial_write
	lsl  r20
	dec  r21
	brne binary_loop

	pop  r21
	ret


;==============================================================
;  HEX DISPLAY
;==============================================================

hexa_display:
	push r21
	mov  r21, r20

	; Upper nibble
	andi r21, 0xF0
	lsr  r21
	lsr  r21
	lsr  r21
	lsr  r21
	rcall hex_digit

	; Lower nibble
	mov  r21, r20
	andi r21, 0x0F
	rcall hex_digit

	pop  r21
	ret


hex_digit:
	cpi  r21, 10
	brlo digit_is_num
	subi r21, -'A' + 10        ; A–F
	rjmp digit_out

digit_is_num:
	subi r21, -'0'             ; 0–9

digit_out:
	mov  r16, r21
	rcall serial_write
	ret


;==============================================================
;  DECIMAL DISPLAY (BIN→BCD)
;==============================================================

decimal_display:
	push tBCD0_reg
	push tBCD1_reg
	push tBCD2_reg
	push cnt16a
	push tmp16a

	rcall bin2BCD16	

	; ---------- tBCD1 ----------
	mov  r18, tBCD1_reg
	mov  r19, tBCD1_reg

	andi r19, 0xF0
	lsr  r19
	lsr  r19
	lsr  r19
	lsr  r19

	andi r18, 0x0F

	ldi  r16, '0'
	add  r16, r19
	rcall serial_write

	ldi  r16, '0'
	add  r16, r18
	rcall serial_write

	; ---------- tBCD0 ----------
	mov  r18, tBCD0_reg
	mov  r19, tBCD0_reg

	andi r19, 0xF0
	lsr  r19
	lsr  r19
	lsr  r19
	lsr  r19

	andi r18, 0x0F

	ldi  r16, '0'
	add  r16, r19
	rcall serial_write

	ldi  r16, '0'
	add  r16, r18
	rcall serial_write

	pop  tmp16a
	pop  cnt16a
	pop  tBCD2_reg
	pop  tBCD1_reg
	pop  tBCD0_reg
	ret


;==============================================================
;  TEMPERATURE DISPLAY (mV → °C)
;==============================================================

temp_display:
	push mp16uL
	push mp16uH
	push m16u0
	push m16u1
	push m16u2
	push m16u3
	push mcnt16u

	; Multiplier = 2500 mV reference
	ldi  mp16uL, LOW(2500)
	ldi  mp16uH, HIGH(2500)

	; Multiply (24-bit result) then >> 4
	rcall mpy16u
	ldi  r16, 4

loop:
	lsr  m16u2
	ror  m16u1
	dec  r16
	brne loop

	; Copy to dividend
	mov  dd16uH, m16u2
	mov  dd16uL, m16u1

	; Divide by 10 mV/°C
	ldi  dv16uL, 10
	clr  dv16uH
	rcall div16u

	; Subtract 50°C offset
	subi dres16uL, 50
	sbci dres16uH, 0

	; If negative, print '-'
	cpi  dres16uL, 200
	brlo temp_ready

	push r16
	ldi  r16, '-'
	rcall serial_write
	pop  r16

	; Two’s-complement magnitude
	clr  dres16uH
	mov  r18, dres16uL
	ldi  dres16uL, 255
	sub  dres16uL, r18

temp_ready:
	mov  fbinH, dres16uH
	mov  fbinL, dres16uL
	rcall decimal_display

	; Units
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'C'
	rcall serial_write

	pop  mcnt16u
	pop  m16u3
	pop  m16u2
	pop  m16u1
	pop  m16u0
	pop  mp16uH
	pop  mp16uL
	ret


;==============================================================
;  500ms DELAY
;==============================================================

delay_500ms:
	push r29
	push r30
	push r31

	ldi  r30, LOW(2592)
	ldi  r31, HIGH(2592)

outer_loop:
	ldi  r29, 0xFF

inner_loop:
	dec  r29
	brne inner_loop
	sbiw r31:r30, 1
	brne outer_loop

	pop  r31
	pop  r30
	pop  r29
	ret


;==============================================================
;  DATA SECTION
;==============================================================

.dseg
tBCD0: .byte 1                 ; BCD digits 1:0
tBCD1: .byte 1                 ; BCD digits 3:2
tBCD2: .byte 1                 ; BCD digit 4

.cseg
.def tBCD0_reg = r13
.def tBCD1_reg = r14
.def tBCD2_reg = r15

.def fbinL = r16
.def fbinH = r17

.def cnt16a = r18
.def tmp16a = r19


;==============================================================
;  BIN → BCD (16-BIT)
;==============================================================

bin2BCD16:
	push fbinL
	push fbinH
	push cnt16a
	push tmp16a

	ldi  cnt16a, 16
	ldi  r20, 0x00
	sts  tBCD0, r20
	sts  tBCD1, r20
	sts  tBCD2, r20

bBCDx_1:
	lds  tBCD0_reg, tBCD0
	lds  tBCD1_reg, tBCD1
	lds  tBCD2_reg, tBCD2

	lsl  fbinL
	rol  fbinH
	rol  tBCD0_reg
	rol  tBCD1_reg
	rol  tBCD2_reg

	sts  tBCD0, tBCD0_reg
	sts  tBCD1, tBCD1_reg
	sts  tBCD2, tBCD2_reg

	dec  cnt16a
	brne bBCDx_2

	pop  tmp16a
	pop  cnt16a
	pop  fbinH
	pop  fbinL
	ret

bBCDx_2:
	ldi  ZL, LOW(tBCD2 + 1)
	ldi  ZH, HIGH(tBCD2 + 1)

bBCDx_3:
	ld   tmp16a, -Z
	subi tmp16a, -$03
	sbrc tmp16a, 3
	st   Z, tmp16a

	ld   tmp16a, Z
	subi tmp16a, -$30
	sbrc tmp16a, 7
	st   Z, tmp16a

	cpi  ZL, LOW(tBCD0)
	brne bBCDx_3
	cpi  ZH, HIGH(tBCD0)
	brne bBCDx_3

	rjmp bBCDx_1


;==============================================================
;  16-BIT UNSIGNED MULTIPLY
;==============================================================

.def mc16uL = r16
.def mc16uH = r17
.def mp16uL = r18
.def mp16uH = r19
.def m16u0  = r18
.def m16u1  = r19
.def m16u2  = r20
.def m16u3  = r21
.def mcnt16u = r22

mpy16u:
	clr  m16u3
	clr  m16u2
	ldi  mcnt16u, 16
	lsr  mp16uH
	ror  mp16uL

m16u_1:
	brcc noad8
	add  m16u2, mc16uL
	adc  m16u3, mc16uH
noad8:
	ror  m16u3
	ror  m16u2
	ror  m16u1
	ror  m16u0
	dec  mcnt16u
	brne m16u_1
	ret


;==============================================================
;  16-BIT UNSIGNED DIVIDE
;==============================================================

.def drem16uL = r14
.def drem16uH = r15
.def dres16uL = r16
.def dres16uH = r17
.def dd16uL   = r16
.def dd16uH   = r17
.def dv16uL   = r18
.def dv16uH   = r19
.def dcnt16u  = r20

div16u:
	clr  drem16uL
	sub  drem16uH, drem16uH
	ldi  dcnt16u, 17

d16u_1:
	rol  dd16uL
	rol  dd16uH
	dec  dcnt16u
	brne d16u_2
	ret

d16u_2:
	rol  drem16uL
	rol  drem16uH
	sub  drem16uL, dv16uL
	sbc  drem16uH, dv16uH
	brcc d16u_3

	add  drem16uL, dv16uL
	adc  drem16uH, dv16uH
	clc
	rjmp d16u_1

d16u_3:
	sec
	rjmp d16u_1
