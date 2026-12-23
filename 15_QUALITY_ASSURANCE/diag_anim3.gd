extends SceneTree

func _mk(holder: Node3D, add_before_build: bool) -> AnimationTree:
	var p := AnimationPlayer.new(); holder.add_child(p)
	var lib := AnimationLibrary.new(); p.add_animation_library(&"", lib)
	for nm in [&"idle", &"punch_jab"]:
		var a := Animation.new(); a.length = 0.4
		var t := a.add_track(Animation.TYPE_VALUE)
		a.track_set_path(t, NodePath("%s:position" % holder.get_path_to(holder)))
		a.track_insert_key(t, 0.0, Vector3.ZERO)
		lib.add_animation(nm, a)
	var tr := AnimationTree.new(); holder.add_child(tr)
	tr.anim_player = tr.get_path_to(p)
	var sm := AnimationNodeStateMachine.new()
	for nm in [&"idle", &"punch_jab"]:
		var sn := AnimationNodeAnimation.new(); sn.animation = nm; sm.add_node(nm, sn)
	var t1 := AnimationNodeStateMachineTransition.new()
	t1.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	sm.add_transition(&"punch_jab", &"idle", t1)
	tr.tree_root = sm
	tr.active = true
	var pb: AnimationNodeStateMachinePlayback = tr.get("parameters/playback")
	tr.advance(0.0)
	pb.start(&"idle")
	tr.advance(0.01)
	return tr

func _initialize() -> void:
	await process_frame

	# variant B: built while holder NOT in tree (same as game)
	var hb := Node3D.new()
	var tb := _mk(hb, false)
	root.add_child(hb)
	var pbb: AnimationNodeStateMachinePlayback = tb.get("parameters/playback")
	print("B start cur=", pbb.get_current_node())
	pbb.travel(&"punch_jab")
	tb.advance(0.05)
	print("B travel cur=", pbb.get_current_node(), " path=", pbb.get_travel_path(), " playing=", pbb.is_playing())
	pbb.start(&"punch_jab")
	tb.advance(0.05)
	print("B start->punch cur=", pbb.get_current_node())
	quit(0)
