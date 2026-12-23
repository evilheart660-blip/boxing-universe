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
	print("DIAG same_playback=", a._tree.get("parameters/playback") == a._playback)
	print("DIAG states=", sm.states if "states" in sm else "n/a")
	print("DIAG node_list=", sm.get_node_list())
	print("DIAG transition_count=", sm.get_transition_count())
	a._playback.start(&"punch_jab")
	print("DIAG queued playing=", a._playback.is_playing())
	for i in 3:
		a._tree.advance(0.05)
		print("DIAG adv", i, " state=", a._playback.get_current_node(), " anim=", a._player.current_animation, " path=", a._playback.get_travel_path())
	await process_frame
	print("DIAG frame state=", a._playback.get_current_node(), " anim=", a._player.current_animation, " pass=", a._tree.get_last_process_pass())
	quit(0)
