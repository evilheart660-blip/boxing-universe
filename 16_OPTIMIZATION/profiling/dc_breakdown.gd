extends SceneTree
## Draw-call breakdown: toggle each contributor and print the delta.
func _dc() -> float:
	for i in 25:
		await process_frame
	var dc := 0.0
	for i in 40:
		await process_frame
		dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return dc / 40.0


func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	fight.phase = "fight"
	await process_frame
	print("DCBASE %.0f" % await _dc())
	if fight.hud != null:
		fight.hud.visible = false
		print("DCNOHUD %.0f" % await _dc())
		fight.hud.visible = true
	var we: WorldEnvironment = null
	for c in fight.arena.get_children():
		if c is WorldEnvironment:
			we = c
	if we != null and we.environment != null:
		we.environment.glow_enabled = false
		print("DCNOGLOW %.0f" % await _dc())
		we.environment.glow_enabled = true
	if fight.arena.get_node_or_null("Crowd") != null:
		fight.arena.get_node_or_null("Crowd").visible = false
		print("DCNOCROWD %.0f" % await _dc())
		fight.arena.get_node_or_null("Crowd").visible = true
	fight.p_visual.visible = false
	fight.e_visual.visible = false
	print("DCNOFIGHTERS %.0f" % await _dc())
	fight.arena.visible = false
	print("DCNOARENA %.0f" % await _dc())
	quit(0)
