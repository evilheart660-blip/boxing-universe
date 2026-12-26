extends SceneTree
## Probe: what drives draw calls in the fight scene? 4 configs, same frame.

func _measure(tag: String, fight) -> void:
	for i in 30:
		await process_frame
	var dc := 0.0
	for i in 60:
		await process_frame
		dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	print("DCPROBE %s draw_calls=%.0f" % [tag, dc / 60.0])


func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	fight.phase = "fight"
	var meshes := 0
	var stack: Array = [fight]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is MeshInstance3D:
			meshes += 1
		for c in n.get_children():
			stack.append(c)
	print("DCPROBE mesh_instances=%d" % meshes)
	await _measure("baseline", fight)
	# config A: all shadows off
	var spots: Array = []
	stack = [fight]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is SpotLight3D or n is DirectionalLight3D:
			spots.append(n)
			n.shadow_enabled = false
		for c in n.get_children():
			stack.append(c)
	print("DCPROBE lights=%d" % spots.size())
	await _measure("no_shadows", fight)
	# config B: hide arena crowd + truss (count draw delta)
	var arena = fight.arena
	if arena:
		var crowd = arena.get_node_or_null("Crowd")
		if crowd:
			crowd.visible = false
		await _measure("no_crowd", fight)
		if crowd:
			crowd.visible = true
	# config C: hide fighters' visuals
	fight.p_visual.visible = false
	fight.e_visual.visible = false
	await _measure("no_fighters", fight)
	quit(0)
