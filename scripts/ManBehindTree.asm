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
