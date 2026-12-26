extends SceneTree
## Probe: variant C — copied player parented to the model, default root_node "..".

func _initialize() -> void:
	await process_frame
	var vis := BxBoxerVisual.new()
	root.add_child(vis)
	vis.build()
	await process_frame
	var src: AnimationPlayer = vis._src_player
	var model: Node3D = vis._model
	var skel: Skeleton3D = vis._skel
	var ap := AnimationPlayer.new()
	ap.name = "FixPlayer"
	model.add_child(ap)
	var lib := AnimationLibrary.new()
	for cn in src.get_animation_list():
		lib.add_animation(cn, src.get_animation(cn).duplicate(true))
	ap.add_animation_library(&"", lib)
	src.active = false
	print("PROBE C root_node=", ap.root_node, " resolves=", ap.get_node_or_null(ap.root_node) != null, " root=", ap.get_node_or_null(ap.root_node))
	var a: Animation = ap.get_animation("punch_jab")
	var m: Node = ap.get_node_or_null(ap.root_node)
	for i in min(3, a.get_track_count()):
		var tp := a.track_get_path(i)
		print("  C track", i, " path=", tp, " resolves=", m.get_node_or_null(NodePath(str(tp).split(":")[0])) != null)
	for cn in ["punch_jab", "punch_cross", "idle_guard"]:
		var an: Animation = ap.get_animation(cn)
		for ph in [0.0, 0.5, 1.0]:
			ap.play(cn, 0.05, 1.0)
			ap.seek(ph * an.length, true)
			skel.force_update_all_bone_transforms()
			print("PROBE C ", cn, " phase=", ph, " hand_l=", skel.get_bone_global_pose(skel.find_bone("hand_l")).origin)
	quit(0)
