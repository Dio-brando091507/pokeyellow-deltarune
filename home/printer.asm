; Printer and serial-link support is disabled in this emulator-only build.
; Keep empty entry points for remaining interrupt/VBlank call sites.

PrinterSerial::
	ret

SerialFunction::
	ret

; causes the text box to close without waiting for a button press after displaying text
DisableWaitingAfterTextDisplay::
	ld a, $01
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ret
