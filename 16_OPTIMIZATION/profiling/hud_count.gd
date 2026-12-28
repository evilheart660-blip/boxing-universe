extends SceneTree
func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	await process_frame
	var hud = fight.hud
	var counts := {}
	var stack: Array = [hud]
	while not stack.is_empty():
		var n = stack.pop_back()
		var k = n.get_class()
		counts[k] = counts.get(k, 0) + 1
		for c in n.get_children():
			stack.append(c)
	print("HUDNODES ", counts)
	quit(0)
