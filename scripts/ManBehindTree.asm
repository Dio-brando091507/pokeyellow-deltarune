ManBehindTree_Script:
	call EnableAutoTextBoxDrawing
	ret

ManBehindTree_TextPointers:
	def_text_pointers
	dw_const ManBehindTreeTreeText, TEXT_MANBEHINDTREE_TREE

ManBehindTreeTreeText:
	text_far _ManBehindTreeTreeText
	text_end
