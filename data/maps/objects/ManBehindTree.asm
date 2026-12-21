ManBehindTree_Object:
	db $00 ; border block

	def_warp_events
	warp_event 10, 18, LAST_MAP, 3

	def_bg_events
	bg_event 10, 6, TEXT_MANBEHINDTREE_TREE

	def_object_events

	def_warps_to MAN_BEHIND_TREE
