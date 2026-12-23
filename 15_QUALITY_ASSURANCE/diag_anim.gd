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
	var sm = a._tree.tree_root
	print("DIAG active=", a._tree.active, " states=", sm.get_node_list())
	print("DIAG transitions_idle=", sm.get_transition_list() if sm.has_method("get_transition_list") else "n/a")
	print("DIAG state0=", a.get_current_state(), " playing=", a._playback.is_playing())
	a.set_state(1)
	print("DIAG queued=", a.get_current_state())
	a._tree.advance(0.05)
	print("DIAG adv1=", a.get_current_state(), " playing=", a._playback.is_playing())
	await process_frame
	await process_frame
	print("DIAG frames=", a.get_current_state(), " playing=", a._playback.is_playing())
	print("DIAG travel_path=", a._playback.get_travel_path())
	quit(0)
