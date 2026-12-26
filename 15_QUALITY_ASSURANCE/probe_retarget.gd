extends SceneTree
## Probe: does the retargeted AnimationPlayer drive bones?

func _initialize() -> void:
	await process_frame
	var vis := BxBoxerVisual.new()
	root.add_child(vis)
	vis.build()
	await process_frame
	print("PROBE built=", vis._built, " player=", vis._player, " src=", vis._src_player)
	var p: AnimationPlayer = vis._player
	print("PROBE player name=", p.name, " root_node=", p.root_node, " resolves=", p.get_node_or_null(p.root_node) != null)
	print("PROBE skel path from vis=", vis.get_path_to(vis._skel))
	print("PROBE anims=", p.get_animation_list())
	var a: Animation = p.get_animation("punch_jab")
	print("PROBE punch_jab tracks=", a.get_track_count(), " len=", a.length)
	var ok = p.get_node_or_null(p.root_node)
	for i in min(4, a.get_track_count()):
		var tp := a.track_get_path(i)
		print("  track", i, " type=", a.track_get_type(i), " path=", tp, " first=", str(tp).split(":")[0], " resolves=", ok.get_node_or_null(NodePath(str(tp).split(":")[0])) != null if ok else "NOROOT")
	for ph in [0.0, 0.5, 1.0]:
		vis.scrub_clip("punch_jab", ph)
		print("PROBE phase=", ph, " clip_now=", vis.get_current_clip(), " playing=", p.is_playing(), " pos=", p.current_animation_position, " hand_l=", vis.get_bone_global("hand.L"), " lowerarm_l_rot=", vis._skel.get_bone_pose_rotation(vis._bone_idx["forearm.L"]))
	# raw src player comparison
	var sp: AnimationPlayer = vis._src_player
	print("PROBE src root_node=", sp.root_node, " active=", sp.active, " playing=", sp.is_playing())
	sp.active = true
	sp.play("punch_jab")
	sp.seek(0.0, true)
	vis._skel.force_update_all_bone_transforms()
	var h0: Vector3 = vis.get_bone_global("hand.L")
	sp.seek(0.5 * sp.get_animation("punch_jab").length, true)
	vis._skel.force_update_all_bone_transforms()
	var h1: Vector3 = vis.get_bone_global("hand.L")
	print("PROBE src-player hand_l at 0=", h0, " at .5=", h1, " dz=", h1.z - h0.z)
	quit(0)
