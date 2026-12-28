extends SceneTree
func _dc() -> float:
	for i in 12:
		await process_frame
	var dc := 0.0
	for i in 20:
		await process_frame
		dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return dc / 20.0

func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	await process_frame
	var hud = fight.hud
	var top: Control = null
	for c in hud.get_children():
		if c is Control and c.size.y >= 100 and c.position == Vector2.ZERO:
			top = c
	print("TFOUND ", top != null, " kids=", top.get_child_count() if top else -1)
	var base := await _dc()
	print("TBASE %.0f" % base)
	for c in top.get_children():
		c.visible = false
		var d := await _dc()
		c.visible = true
		print("TOPOFF ", c.get_class(), " ", c.name, " delta=", "%.0f" % (base - d), " text=", (c.text if "text" in c else ""))
	# label style experiment: strip shadow/outline from all labels
	var stack: Array = [hud]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is Label:
			n.remove_theme_color_override("font_shadow_color")
			n.remove_theme_constant_override("shadow_offset_x")
			n.remove_theme_constant_override("shadow_offset_y")
			n.remove_theme_constant_override("outline_size")
		for cc in n.get_children():
			stack.append(cc)
	print("TNOSHADOW %.0f" % await _dc())
	quit(0)
