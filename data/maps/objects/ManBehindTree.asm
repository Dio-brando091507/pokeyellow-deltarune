ManBehindTree_Object:
	db $03 ; border block

	def_warp_events
	warp_event 10, 16, LAST_MAP, 3

	def_bg_events
	bg_event 8, 4, TEXT_MANBEHINDTREE_TREE_NORTH
	bg_event 9, 6, TEXT_MANBEHINDTREE_TREE_EAST
	bg_event 8, 7, TEXT_MANBEHINDTREE_TREE_SOUTH
	bg_event 6, 6, TEXT_MANBEHINDTREE_TREE_WEST

	def_object_events

	def_warps_to MAN_BEHIND_TREE
