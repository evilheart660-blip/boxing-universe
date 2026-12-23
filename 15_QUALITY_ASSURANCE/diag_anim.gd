extends SceneTree

func _initialize() -> void:
	await process_frame
	var fight_scene = load("res://scenes/fight.tscn")
	var fight = fight_scene.instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	var a = fight.p_anim
	print("DIAG initial=", a.get_current_state())
	a.set_state(1)
	print("DIAG after set_state=", a.get_current_state())
	a._tree.advance(0.05)
	print("DIAG after advance=", a.get_current_state())
	a._playback.start(&"punch_jab")
	print("DIAG after manual start=", a.get_current_state())
	a._tree.advance(0.05)
	print("DIAG after advance2=", a.get_current_state())
	a._tree.advance(0.5)
	print("DIAG after advance3=", a.get_current_state())
	print("DIAG playback path ok=", a._playback != null, " active=", a._tree.active)
	quit(0)
