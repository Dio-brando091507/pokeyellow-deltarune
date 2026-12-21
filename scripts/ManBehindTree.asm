ManBehindTree_Script:
	call DisablePikachuOverworldSpriteDrawing
	call EnableAutoTextBoxDrawing
	ret

ManBehindTree_TextPointers:
	def_text_pointers
	dw_const ManBehindTreeTreeText, TEXT_MANBEHINDTREE_TREE_NORTH
	dw_const ManBehindTreeTreeText, TEXT_MANBEHINDTREE_TREE_EAST
	dw_const ManBehindTreeTreeText, TEXT_MANBEHINDTREE_TREE_SOUTH
	dw_const ManBehindTreeTreeText, TEXT_MANBEHINDTREE_TREE_WEST

ManBehindTreeTreeText:
	text_asm
	CheckEvent EVENT_FOUND_TREE_MAN
	jr nz, .alreadyFound
	ld b, EGG
	ld c, 1
	call GiveItem
	jr nc, .bagFull
	SetEvent EVENT_FOUND_TREE_MAN
	ld hl, .FoundText
	call PrintText
	jp TextScriptEnd

.alreadyFound
	ld hl, .AlreadyFoundText
	call PrintText
	jp TextScriptEnd

.bagFull
	ld hl, .BagFullText
	call PrintText
	jp TextScriptEnd

.FoundText:
	text_far _ManBehindTreeFoundText
	text_end

.AlreadyFoundText:
	text_far _ManBehindTreeAlreadyFoundText
	text_end

.BagFullText:
	text_far _ManBehindTreeBagFullText
	text_end
