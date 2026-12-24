extends SceneTree

func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	var a = fight.p_anim
	var sm = a._tree.tree_root
	print("D4 tree_root=", sm.get_class(), " states=", sm.get_node_list().size(), " transitions=", sm.get_transition_count())
	for i in sm.get_transition_count():
		var tr: AnimationNodeStateMachineTransition = sm.get_transition(i)
		print("D4 trans ", sm.get_transition_from(i), " -> ", sm.get_transition_to(i), " advance=", tr.advance_mode)
	print("D4 playback_same=", a._tree.get("parameters/playback") == a._playback)
	print("D4 cur=", a._playback.get_current_node(), " playing=", a._playback.is_playing())
	print("D4 anim_player=", a._tree.anim_player, " in_tree=", a._tree.is_inside_tree(), " active=", a._tree.active, " can_process=", a._tree.can_process())
	a._playback.travel(&"punch_jab")
	print("D4 after travel call cur=", a._playback.get_current_node())
	a._tree.advance(0.05)
	print("D4 after adv cur=", a._playback.get_current_node(), " path=", a._playback.get_travel_path())
	await process_frame
	print("D4 after frame cur=", a._playback.get_current_node())

	# second: fresh director built after being in tree
	var d2: BxAnimationDirector = BxAnimationDirector.new()
	root.add_child(d2)
	d2.setup(fight.player, fight.p_visual)
	var pb2: AnimationNodeStateMachinePlayback = d2._playback
	print("D4b cur=", pb2.get_current_node(), " playing=", pb2.is_playing())
	pb2.travel(&"punch_jab")
	d2._tree.advance(0.05)
	print("D4b after travel+adv cur=", pb2.get_current_node())
	quit(0)
