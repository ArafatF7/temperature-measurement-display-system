;==============================================================
;  AVR128DB48 — Power-On Self-Test (POST) / Splash Screen
;==============================================================

.nolist
.include "AVR128DB48def.inc"
.list


;==============================================================
;  INITIALIZATION
;==============================================================

start:
	sbi  VPORTB_DIR, 0          ; PB0 is output (TX pin of USART3)

	ldi  r16, LOW(1667)         ; Baud rate low
	sts  USART3_BAUDL, r16
	ldi  r16, HIGH(1667)        ; Baud rate high
	sts  USART3_BAUDH, r16

	ldi  r16, 0x03              ; Frame format: 8N1
	sts  USART3_CTRLC, r16

	ldi  r16, 0x40              ; Enable transmitter
	sts  USART3_CTRLB, r16


;==============================================================
;  MAIN LOOP
;==============================================================

main_loop:
	rcall post_home

	; Clear screen
	ldi  r16, '|'
	rcall serial_write
	ldi  r16, '-'
	rcall serial_write

	rcall delay_5s
	rjmp main_loop


;==============================================================
;  POST HOME SCREEN
;==============================================================

post_home:
	push r16

	;---------------- Line 1 ----------------
	;  "ESE280 Fall 2024"
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'E'
	rcall serial_write
	ldi  r16, 'S'
	rcall serial_write
	ldi  r16, 'E'
	rcall serial_write
	ldi  r16, '2'
	rcall serial_write
	ldi  r16, '8'
	rcall serial_write
	ldi  r16, '0'
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'F'
	rcall serial_write
	ldi  r16, 'a'
	rcall serial_write
	ldi  r16, 'l'
	rcall serial_write
	ldi  r16, 'l'
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, '2'
	rcall serial_write
	ldi  r16, '0'
	rcall serial_write
	ldi  r16, '2'
	rcall serial_write
	ldi  r16, '4'
	rcall serial_write

	; Newline
	ldi  r16, 0x0D              ; CR
	rcall serial_write
	ldi  r16, 0x0A              ; LF
	rcall serial_write


	;---------------- Line 2 ----------------
	;  "    Saphal Baral"
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'S'
	rcall serial_write
	ldi  r16, 'a'
	rcall serial_write
	ldi  r16, 'p'
	rcall serial_write
	ldi  r16, 'h'
	rcall serial_write
	ldi  r16, 'a'
	rcall serial_write
	ldi  r16, 'l'
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'B'
	rcall serial_write
	ldi  r16, 'a'
	rcall serial_write
	ldi  r16, 'r'
	rcall serial_write
	ldi  r16, 'a'
	rcall serial_write
	ldi  r16, 'l'
	rcall serial_write

	; Newline
	ldi  r16, 0x0D
	rcall serial_write
	ldi  r16, 0x0A
	rcall serial_write


	;---------------- Line 3 ----------------
	;  "    Laboratory 9"
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'L'
	rcall serial_write
	ldi  r16, 'a'
	rcall serial_write
	ldi  r16, 'b'
	rcall serial_write
	ldi  r16, 'o'
	rcall serial_write
	ldi  r16, 'r'
	rcall serial_write
	ldi  r16, 'a'
	rcall serial_write
	ldi  r16, 't'
	rcall serial_write
	ldi  r16, 'o'
	rcall serial_write
	ldi  r16, 'r'
	rcall serial_write
	ldi  r16, 'y'
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, '9'
	rcall serial_write

	; Newline
	ldi  r16, 0x0D
	rcall serial_write
	ldi  r16, 0x0A
	rcall serial_write


	;---------------- Line 4 ----------------
	;  "  Sensors with ADC"
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'S'
	rcall serial_write
	ldi  r16, 'e'
	rcall serial_write
	ldi  r16, 'n'
	rcall serial_write
	ldi  r16, 's'
	rcall serial_write
	ldi  r16, 'o'
	rcall serial_write
	ldi  r16, 'r'
	rcall serial_write
	ldi  r16, 's'
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'w'
	rcall serial_write
	ldi  r16, 'i'
	rcall serial_write
	ldi  r16, 't'
	rcall serial_write
	ldi  r16, 'h'
	rcall serial_write
	ldi  r16, ' '
	rcall serial_write
	ldi  r16, 'A'
	rcall serial_write
	ldi  r16, 'D'
	rcall serial_write
	ldi  r16, 'C'
	rcall serial_write

	rcall delay_5s

	; Clear screen
	ldi  r16, '|'
	rcall serial_write
	ldi  r16, '-'
	rcall serial_write

	pop  r16
	ret


;==============================================================
;  SERIAL WRITE
;==============================================================

serial_write:
	push r17
	sts  USART3_TXDATAL, r16    ; send byte

dreif_check:
	lds  r17, USART3_STATUS     ; check status
	sbrs r17, 5                 ; wait for DREIF = 1
	rjmp dreif_check

	pop  r17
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
;  5 SECOND DELAY (10 × 500ms)
;==============================================================

delay_5s:
	ldi  r18, 10                ; 10 × 500 ms = 5 s
delay_5s_loop:
	rcall delay_500ms
	dec  r18
	brne delay_5s_loop
