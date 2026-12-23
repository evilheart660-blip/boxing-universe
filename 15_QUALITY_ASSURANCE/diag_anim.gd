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
	print("DIAG state0=", a._playback.get_current_node(), " anim=", a._player.current_animation, " pass=", a._tree.get_last_process_pass())
	a._playback.start(&"punch_jab")
	for i in 3:
		a._tree.advance(0.05)
		print("DIAG adv", i, " state=", a._playback.get_current_node(), " anim=", a._player.current_animation, " pass=", a._tree.get_last_process_pass(), " path=", a._playback.get_travel_path())
	a._playback.travel(&"idle")
	a._tree.advance(0.05)
	print("DIAG travel->idle state=", a._playback.get_current_node(), " anim=", a._player.current_animation)
	quit(0)
