	.section	__TEXT,__text,regular,pure_instructions
	.build_version macos, 26, 0	sdk_version 26, 1
	.globl	_main                           ; -- Begin function main
	.p2align	2
_main:                                  ; @main
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #96
	stp	x29, x30, [sp, #80]             ; 16-byte Folded Spill
	add	x29, sp, #80
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	stur	wzr, [x29, #-4]
	b	LBB0_1
LBB0_1:                                 ; =>This Inner Loop Header: Depth=1
	bl	_fork
	stur	w0, [x29, #-8]
	b	LBB0_2
LBB0_2:                                 ;   in Loop: Header=BB0_1 Depth=1
	ldur	w9, [x29, #-8]
	mov	w8, #0                          ; =0x0
	adds	w9, w9, #1
	stur	w8, [x29, #-12]                 ; 4-byte Folded Spill
	b.ne	LBB0_4
	b	LBB0_3
LBB0_3:                                 ;   in Loop: Header=BB0_1 Depth=1
	bl	___error
	ldr	w8, [x0]
	subs	w8, w8, #35
	cset	w8, eq
	stur	w8, [x29, #-12]                 ; 4-byte Folded Spill
	b	LBB0_4
LBB0_4:                                 ;   in Loop: Header=BB0_1 Depth=1
	ldur	w8, [x29, #-12]                 ; 4-byte Folded Reload
	tbnz	w8, #0, LBB0_1
	b	LBB0_5
LBB0_5:
	ldur	w8, [x29, #-8]
	adds	w8, w8, #1
	b.ne	LBB0_7
	b	LBB0_6
LBB0_6:
	adrp	x8, ___stderrp@GOTPAGE
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
	ldr	x8, [x8]
	stur	x8, [x29, #-24]                 ; 8-byte Folded Spill
	bl	___error
	mov	x8, x0
	ldur	x0, [x29, #-24]                 ; 8-byte Folded Reload
	ldr	w8, [x8]
                                        ; kill: def $x8 killed $w8
	mov	x9, sp
	str	x8, [x9]
	adrp	x1, l_.str@PAGE
	add	x1, x1, l_.str@PAGEOFF
	bl	_fprintf
	mov	w8, #1                          ; =0x1
	stur	w8, [x29, #-4]
	b	LBB0_10
LBB0_7:
	ldur	w8, [x29, #-8]
	cbnz	w8, LBB0_9
	b	LBB0_8
LBB0_8:
	adrp	x8, ___stdoutp@GOTPAGE
	ldr	x8, [x8, ___stdoutp@GOTPAGEOFF]
	ldr	x8, [x8]
	stur	x8, [x29, #-32]                 ; 8-byte Folded Spill
	bl	_getpid
	stur	w0, [x29, #-36]                 ; 4-byte Folded Spill
	bl	_getppid
	ldur	w11, [x29, #-36]                ; 4-byte Folded Reload
	mov	x10, x0
	ldur	x0, [x29, #-32]                 ; 8-byte Folded Reload
	mov	x9, sp
                                        ; implicit-def: $x8
	mov	x8, x11
	str	x8, [x9]
                                        ; implicit-def: $x8
	mov	x8, x10
	str	x8, [x9, #8]
	adrp	x1, l_.str.1@PAGE
	add	x1, x1, l_.str.1@PAGEOFF
	bl	_fprintf
	stur	wzr, [x29, #-4]
	b	LBB0_10
LBB0_9:
	adrp	x8, ___stdoutp@GOTPAGE
	ldr	x8, [x8, ___stdoutp@GOTPAGEOFF]
	ldr	x8, [x8]
	str	x8, [sp, #32]                   ; 8-byte Folded Spill
	bl	_getpid
	str	w0, [sp, #28]                   ; 4-byte Folded Spill
	bl	_getppid
	ldr	w11, [sp, #28]                  ; 4-byte Folded Reload
	mov	x10, x0
	ldr	x0, [sp, #32]                   ; 8-byte Folded Reload
	mov	x9, sp
                                        ; implicit-def: $x8
	mov	x8, x11
	str	x8, [x9]
                                        ; implicit-def: $x8
	mov	x8, x10
	str	x8, [x9, #8]
	adrp	x1, l_.str.2@PAGE
	add	x1, x1, l_.str.2@PAGEOFF
	bl	_fprintf
	mov	x0, #0                          ; =0x0
	bl	_wait
	stur	wzr, [x29, #-4]
	b	LBB0_10
LBB0_10:
	ldur	w0, [x29, #-4]
	ldp	x29, x30, [sp, #80]             ; 16-byte Folded Reload
	add	sp, sp, #96
	ret
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__cstring,cstring_literals
l_.str:                                 ; @.str
	.asciz	"fork() impossible, errno=%d\n"

l_.str.1:                               ; @.str.1
	.asciz	"Fils: PID=%d, PPID=%d\n"

l_.str.2:                               ; @.str.2
	.asciz	"P\303\250re : PID=%d, PPID:%d\n"

.subsections_via_symbols
