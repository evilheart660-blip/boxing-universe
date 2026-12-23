extends SceneTree

func _initialize() -> void:
	await process_frame
	var holder := Node3D.new()
	root.add_child(holder)

	# ---------- variant A: player -> tree, both added, then tree_root set ----------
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
	tr.tree_root = sm
	tr.active = true
	var pb: AnimationNodeStateMachinePlayback = tr.get("parameters/playback")
	print("A type=", pb.get_class(), " cur=", pb.get_current_node())
	pb.travel(&"punch_jab")
	tr.advance(0.05)
	print("A after travel cur=", pb.get_current_node(), " path=", pb.get_travel_path(), " playing=", pb.is_playing())
	tr.advance(0.05)
	print("A after 2nd cur=", pb.get_current_node(), " anim=", p.current_animation)
	pb.start(&"punch_jab")
	tr.advance(0.05)
	print("A after start cur=", pb.get_current_node(), " anim=", p.current_animation)
	await process_frame
	tr.advance(0.05)
	print("A after frame cur=", pb.get_current_node(), " anim=", p.current_animation)
	quit(0)
