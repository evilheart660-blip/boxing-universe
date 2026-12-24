extends SceneTree

func _mk(holder: Node3D, with_start: bool, with_transitions: bool) -> AnimationTree:
	var p := AnimationPlayer.new(); holder.add_child(p)
	var lib := AnimationLibrary.new(); p.add_animation_library(&"", lib)
	for nm in [&"idle", &"punch_jab"]:
		var a := Animation.new(); a.length = 0.4
		var t := a.add_track(Animation.TYPE_VALUE)
		a.track_set_path(t, NodePath("%s:position" % holder.get_path_to(holder)))
		a.track_insert_key(t, 0.0, Vector3.ZERO)
		lib.add_animation(nm, a)
	var tr := AnimationTree.new(); tr.name = "T" + str(randi() % 1000); holder.add_child(tr)
	tr.anim_player = tr.get_path_to(p)
	var sm := AnimationNodeStateMachine.new()
	for nm in [&"idle", &"punch_jab"]:
		var sn := AnimationNodeAnimation.new(); sn.animation = nm; sm.add_node(nm, sn)
	if with_transitions:
		var t1 := AnimationNodeStateMachineTransition.new()
		t1.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
		sm.add_transition(&"punch_jab", &"idle", t1)
	tr.tree_root = sm
	tr.active = true
	var pb: AnimationNodeStateMachinePlayback = tr.get("parameters/playback")
	if with_start:
		tr.advance(0.0)
		pb.start(&"idle")
		tr.advance(0.01)
	return tr

func _probe(tag: String, with_start: bool, with_trans: bool) -> void:
	var h := Node3D.new()
	root.add_child(h)
	var tr := _mk(h, with_start, with_trans)
	var pb: AnimationNodeStateMachinePlayback = tr.get("parameters/playback")
	print("D5 ", tag, " before=", pb.get_current_node(), " playing=", pb.is_playing())
	pb.travel(&"punch_jab")
	tr.advance(0.05)
	print("D5 ", tag, " after=", pb.get_current_node(), " path=", pb.get_travel_path())

func _initialize() -> void:
	await process_frame
	_probe("A_nostart_notrans", false, false)
	_probe("B_start_notrans", true, false)
	_probe("C_nostart_trans", false, true)
	_probe("D_start_trans", true, true)
	quit(0)
