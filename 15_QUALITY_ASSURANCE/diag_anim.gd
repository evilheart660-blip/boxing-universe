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
	print("DIAG in_tree=", a.is_inside_tree(), " tree_in_tree=", a._tree.is_inside_tree())
	print("DIAG active=", a._tree.active, " root=", a._tree.tree_root, " sm_class=", a._tree.tree_root.get_class() if a._tree.tree_root else "null")
	print("DIAG anim_player=", a._tree.anim_player, " resolves=", a._tree.get_node_or_null(a._tree.anim_player) != null)
	print("DIAG clips=", a._player.get_animation_list())
	print("DIAG invalid=", a._tree.is_state_invalid(), " reason=", a._tree.get_invalid_state_reason())
	print("DIAG pass0=", a._tree.get_last_process_pass(), " state=", a.get_current_state())
	a._tree.advance(0.05)
	print("DIAG pass1=", a._tree.get_last_process_pass(), " state=", a.get_current_state())
	a.set_state(1)
	print("DIAG queued state=", a.get_current_state(), " playing=", a._playback.is_playing())
	a._tree.advance(0.05)
	print("DIAG after advance state=", a.get_current_state(), " playing=", a._playback.is_playing(), " path=", a._playback.get_travel_path())
	await process_frame
	await process_frame
	print("DIAG after frames state=", a.get_current_state(), " pass=", a._tree.get_last_process_pass())
	print("DIAG facing check sm states:")
	var sm = a._tree.tree_root
	for nm in sm.get_node_list():
		print("   state ", nm)
	quit(0)
