ManBehindTree_Script:
	call DisablePikachuOverworldSpriteDrawing
	call EnableAutoTextBoxDrawing
	ld hl, wManBehindTreeEjectFlag
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
	jp ManBehindTreeEjectToPallet ; home/overworld.asm, never returns

ManBehindTree_TextPointers:
	def_text_pointers
	dw_const ManBehindTreeSideText,  TEXT_MANBEHINDTREE_TREE_NORTH
	dw_const ManBehindTreeSideText,  TEXT_MANBEHINDTREE_TREE_EAST
	dw_const ManBehindTreeSouthText, TEXT_MANBEHINDTREE_TREE_SOUTH
	dw_const ManBehindTreeSideText,  TEXT_MANBEHINDTREE_TREE_WEST

; Facing the tree from the south: he is behind it, nothing else happens.
ManBehindTreeSouthText:
	text_asm
	CheckEvent EVENT_FOUND_TREE_MAN
	jr nz, ManBehindTreeAfterChoice
	ld hl, ManBehindTreeBehindText
	call PrintText
	jp TextScriptEnd

; Facing the tree from a side: the man offers the EGG.
ManBehindTreeSideText:
	text_asm
	CheckEvent EVENT_FOUND_TREE_MAN
	jr nz, ManBehindTreeAfterChoice
	ld hl, ManBehindTreeOfferText
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .no
	ld b, EGG
	ld c, 1
	call GiveItem
	jr nc, .bagFull
	SetEvent EVENT_FOUND_TREE_MAN
	ld hl, ManBehindTreeGotEggText
	call PrintText
	jp TextScriptEnd
.no
	SetEvent EVENT_FOUND_TREE_MAN
	SetEvent EVENT_TREE_MAN_NOT_HERE
	ld hl, ManBehindTreeNoManText
	call PrintText
	jp TextScriptEnd
.bagFull
	ld hl, ManBehindTreeBagFullText
	call PrintText
	jp TextScriptEnd

; The choice has been made: first "there isn't a man here", then eject.
ManBehindTreeAfterChoice:
	CheckEvent EVENT_TREE_MAN_NOT_HERE
	jr nz, .eject
	SetEvent EVENT_TREE_MAN_NOT_HERE
	ld hl, ManBehindTreeNoManText
	call PrintText
	jp TextScriptEnd
.eject
	ld hl, ManBehindTreeEjectText
	call PrintText
	ld a, 1
	ld [wManBehindTreeEjectFlag], a ; the map script does the warp once the text is closed
	jp TextScriptEnd

ManBehindTreeBehindText:
	text_far _ManBehindTreeTreeText
	text_end

ManBehindTreeOfferText:
	text_far _ManBehindTreeOfferText
	text_end

ManBehindTreeGotEggText:
	text_far _ManBehindTreeGotEggText
	text_end

ManBehindTreeNoManText:
	text_far _ManBehindTreeNoManText
	text_end

ManBehindTreeEjectText:
	text_far _ManBehindTreeEjectText
	text_end

ManBehindTreeBagFullText:
	text_far _ManBehindTreeBagFullText
	text_end


; ---------------------------------------------------------------------------
; EGG, third use: two eyes, a horrible sound, a fake corruption phase and
; finally a real crash (endless "rst $38" that tramples the whole address
; space through the stack). Never returns.
; Interrupts are disabled for the whole sequence, so the game engine (audio,
; VBlank, palettes) is dead and the hardware is driven directly.
; ---------------------------------------------------------------------------
DEF EYE_TILES_PER_ROW EQU 6
DEF EYE_ROWS          EQU 4
DEF EYE_LEFT_OFFSET   EQU 7 * TILEMAP_WIDTH + 2
DEF EYE_RIGHT_OFFSET  EQU 7 * TILEMAP_WIDTH + 12
DEF EYE_PAL_LEFT      EQU 6
DEF EYE_PAL_RIGHT     EQU 7

ManBehindTreeEggFinale::
	di
	call .waitVBlank
	xor a
	ldh [rLCDC], a
	ldh [rSCX], a
	ldh [rSCY], a

; tile graphics
	ld hl, ManBehindTreeEyeTiles
	ld de, vChars0
	ld bc, ManBehindTreeEyeTilesEnd - ManBehindTreeEyeTiles
.copyTiles
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .copyTiles

; clear both tile maps (and the attribute maps on CGB)
	xor a
	ldh [rVBK], a
	call .clearMaps
	ldh a, [hOnCGB]
	and a
	jr z, .skipClearAttr
	ld a, 1
	ldh [rVBK], a
	call .clearMaps
.skipClearAttr

; draw the eyes
	xor a
	ldh [rVBK], a
	ld hl, vBGMap0 + EYE_LEFT_OFFSET
	ld b, 1
	call .drawEye
	ld hl, vBGMap0 + EYE_RIGHT_OFFSET
	ld b, 1
	call .drawEye

; colours
	ldh a, [hOnCGB]
	and a
	jr z, .dmg
	ld a, 1
	ldh [rVBK], a
	ld hl, vBGMap0 + EYE_LEFT_OFFSET
	ld b, EYE_PAL_LEFT
	call .drawEyeAttr
	ld hl, vBGMap0 + EYE_RIGHT_OFFSET
	ld b, EYE_PAL_RIGHT
	call .drawEyeAttr
	xor a
	ldh [rVBK], a
	ld a, $80
	ldh [rBCPS], a
	ld hl, ManBehindTreeEyePalettes
	ld b, 8
.writePal0
	ld a, [hli]
	ldh [rBCPD], a
	dec b
	jr nz, .writePal0
	ld a, $80 | (EYE_PAL_LEFT * 8)
	ldh [rBCPS], a
	ld b, 16
.writePal67
	ld a, [hli]
	ldh [rBCPD], a
	dec b
	jr nz, .writePal67
.dmg
	ld a, %00011011
	ldh [rBGP], a
	ld a, LCDC_ON | LCDC_BLOCK01 | LCDC_BG_ON
	ldh [rLCDC], a

; sound: two pulse channels a semitone apart + noise
	xor a
	ldh [rNR52], a
	ld a, $80
	ldh [rNR52], a
	ld a, $77
	ldh [rNR50], a
	ld a, $FF
	ldh [rNR51], a
	xor a
	ldh [rNR10], a
	ldh [rNR41], a
	ld a, $80
	ldh [rNR11], a
	ldh [rNR21], a
	ld a, $F0
	ldh [rNR12], a
	ldh [rNR22], a
	ldh [rNR42], a
	ld a, $22
	ldh [rNR43], a
	ld a, $80
	ldh [rNR44], a

; phase 1: the eyes, with a slowly rising screech
	ld de, $0600
	ld c, 90
.eyesLoop
	call .waitFrame
	inc de
	call .setPitch
	dec c
	jr nz, .eyesLoop

; phase 2: fake corruption
	ld c, 90
.glitchLoop
	call .waitFrame
	push bc
	call .rand
	and $07
	ldh [rSCX], a
	call .rand
	and $07
	ldh [rSCY], a
	call .rand
	ld e, a
	call .rand
	and $01
	add $05
	ld d, a
	call .setPitch
	ld b, 12
.corruptLoop
	xor a
	ldh [rVBK], a
	call .rand
	and $03
	add HIGH(vBGMap0)
	ld h, a
	call .rand
	ld l, a
	call .rand
	and $1F
	ld [hl], a
	ldh a, [hOnCGB]
	and a
	jr z, .noAttrCorrupt
	ld a, 1
	ldh [rVBK], a
	call .rand
	and $07
	ld [hl], a
	xor a
	ldh [rVBK], a
.noAttrCorrupt
	call .rand
	and $01
	add HIGH(vChars0)
	ld h, a
	call .rand
	ld l, a
	call .rand
	ld [hl], a
	dec b
	jr nz, .corruptLoop
	pop bc
	dec c
	jr nz, .glitchLoop

; phase 3: the real crash. RST $38 repeatedly pushes return addresses.
	ld sp, $A000
.crash
	rst $38
	jr .crash

.waitVBlank
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr nz, .waitVBlank
	ret

.waitFrame
.leaveVBlank
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr z, .leaveVBlank
	jr .waitVBlank

.rand
	jp Random

.setPitch
	ld a, e
	ldh [rNR13], a
	ld a, d
	or $80
	ldh [rNR14], a
	push hl
	ld hl, 17
	add hl, de
	ld a, l
	ldh [rNR23], a
	ld a, h
	or $80
	ldh [rNR24], a
	pop hl
	ret

.clearMaps
	ld hl, vBGMap0
	ld bc, 2 * TILEMAP_AREA
.clearLoop
	xor a
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .clearLoop
	ret

.drawEye
	ld c, EYE_ROWS
.eyeRow
	push hl
	ld d, EYE_TILES_PER_ROW
.eyeCol
	ld a, b
	ld [hli], a
	inc b
	dec d
	jr nz, .eyeCol
	pop hl
	ld de, TILEMAP_WIDTH
	add hl, de
	dec c
	jr nz, .eyeRow
	ret

.drawEyeAttr
	ld c, EYE_ROWS
.attrRow
	push hl
	ld d, EYE_TILES_PER_ROW
.attrCol
	ld a, b
	ld [hli], a
	dec d
	jr nz, .attrCol
	pop hl
	ld de, TILEMAP_WIDTH
	add hl, de
	dec c
	jr nz, .attrRow
	ret

ManBehindTreeEyePalettes:
	dw $0000, $0000, $0000, $0000
	dw $0000, $01B0, $039F, $7FFF
	dw $0000, $30D2, $599F, $7FFF

ManBehindTreeEyeTiles:
	dw \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000 ; blank
	dw \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000001, \`00000111
	dw \`00000000, \`00000000, \`00000000, \`00001111, \`00111122, \`11112222, \`11222222, \`22222222
	dw \`00000000, \`00000000, \`11111111, \`11122111, \`22222110, \`22221100, \`22221000, \`22221000
	dw \`00000000, \`00000000, \`11111111, \`11122111, \`01122222, \`00112222, \`00012222, \`00012222
	dw \`00000000, \`00000000, \`00000000, \`11110000, \`22111100, \`22221111, \`22222211, \`22222222
	dw \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`10000000, \`11100000
	dw \`00001112, \`00011122, \`00011222, \`00111222, \`00112222, \`01112222, \`01112222, \`01122222
	dw \`22222222, \`22223333, \`22233333, \`22233333, \`22223333, \`22222222, \`22222222, \`22222222
	dw \`22221000, \`33210000, \`33310000, \`33310000, \`33210000, \`22210000, \`22210000, \`22210000
	dw \`00012222, \`00001222, \`00001222, \`00001222, \`00001222, \`00001222, \`00001222, \`00001222
	dw \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222
	dw \`21110000, \`22111000, \`22211000, \`22211100, \`22221100, \`22221110, \`22221110, \`22222110
	dw \`01122222, \`01112222, \`01112222, \`00112222, \`00111222, \`00011222, \`00011122, \`00001112
	dw \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222
	dw \`22210000, \`22210000, \`22210000, \`22210000, \`22210000, \`22210000, \`22210000, \`22221000
	dw \`00001222, \`00001222, \`00001222, \`00001222, \`00001222, \`00001222, \`00001222, \`00012222
	dw \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222, \`22222222
	dw \`22222110, \`22221110, \`22221110, \`22221100, \`22211100, \`22211000, \`22111000, \`21110000
	dw \`00000111, \`00000001, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000
	dw \`22222222, \`11222222, \`11112222, \`00111122, \`00001111, \`00000000, \`00000000, \`00000000
	dw \`22221000, \`22221000, \`22221100, \`22222110, \`11122111, \`11111111, \`00000000, \`00000000
	dw \`00012222, \`00012222, \`00112222, \`01122222, \`11122111, \`11111111, \`00000000, \`00000000
	dw \`22222222, \`22222211, \`22221111, \`22111100, \`11110000, \`00000000, \`00000000, \`00000000
	dw \`11100000, \`10000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000, \`00000000
ManBehindTreeEyeTilesEnd:
