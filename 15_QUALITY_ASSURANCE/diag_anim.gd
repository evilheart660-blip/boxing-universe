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
	print("DIAG has_jab=", sm.has_node(&"punch_jab"), " has_idle=", sm.has_node(&"idle"))
	a._playback.travel(&"punch_jab")
	a._tree.advance(0.05)
	print("DIAG travel cur=", a._playback.get_current_node(), " path=", a._playback.get_travel_path(), " playing=", a._playback.is_playing(), " anim=", a._player.current_animation)
	a._tree.advance(0.05)
	print("DIAG travel2 cur=", a._playback.get_current_node(), " anim=", a._player.current_animation)
	quit(0)
