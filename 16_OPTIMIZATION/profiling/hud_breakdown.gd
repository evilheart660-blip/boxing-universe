extends SceneTree
func _dc() -> float:
	for i in 20:
		await process_frame
	var dc := 0.0
	for i in 30:
		await process_frame
		dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return dc / 30.0

func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	await process_frame
	var hud = fight.hud
	print("H0 %.0f" % await _dc())
	for c in hud.get_children():
		c.visible = false
		var d := await _dc()
		print("HIDE ", c.get_class(), " ", c.name, " -> ", "%.0f" % d)
		c.visible = true
	quit(0)
