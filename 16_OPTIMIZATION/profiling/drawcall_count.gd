extends SceneTree
## Headless draw-source counter: builds the fight scene and counts MeshInstance3D
## by owning group (arena parts, fighters, hud) + surface count = draw calls.
func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	await process_frame
	var arena = fight.arena
	var arena_parts := {}
	var total := 0
	var surfaces := 0
	for c in arena.get_children():
		var n := _count(c)
		arena_parts[c.name] = [n[0], n[1]]
		total += n[0]
		surfaces += n[1]
	var fv := _count(fight.p_visual) if fight.p_visual else [0, 0]
	var ev := _count(fight.e_visual) if fight.e_visual else [0, 0]
	print("COUNT arena_meshes=%d arena_surfaces=%d total_meshes=%d total_surfaces=%d" % [total, surfaces, total + fv[0] + ev[0], surfaces + fv[1] + ev[1]])
	print("COUNT player_visual meshes=%d surfaces=%d" % [fv[0], fv[1]])
	print("COUNT enemy_visual meshes=%d surfaces=%d" % [ev[0], ev[1]])
	var keys := arena_parts.keys()
	keys.sort_custom(func(a, b): return arena_parts[a][0] > arena_parts[b][0])
	for k in keys:
		print("PART ", k, " meshes=", arena_parts[k][0], " surfaces=", arena_parts[k][1])
	# shadow-casting lights
	var lights := 0
	var shadows := 0
	var stack: Array = [fight]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is Light3D:
			lights += 1
			if n.shadow_enabled:
				shadows += 1
		for c in n.get_children():
			stack.append(c)
	print("COUNT lights=%d shadow_casting=%d" % [lights, shadows])
	quit(0)


func _count(n: Node) -> Array:
	var m := 0
	var s := 0
	var stack: Array = [n]
	while not stack.is_empty():
		var x = stack.pop_back()
		if x is MeshInstance3D:
			m += 1
			if x.mesh != null:
				s += x.mesh.get_surface_count()
		for c in x.get_children():
			stack.append(c)
	return [m, s]
