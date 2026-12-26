extends SceneTree
## Probe D: blend vs no-blend when scrubbing.

func _initialize() -> void:
	await process_frame
	var vis := BxBoxerVisual.new()
	root.add_child(vis)
	vis.build()
	await process_frame
	var ap: AnimationPlayer = vis._player
	var skel: Skeleton3D = vis._skel
	var a: Animation = ap.get_animation("punch_jab")
	# D1: no blend
	ap.play("punch_jab", 0.0, 1.0)
	ap.seek(0.0, true)
	skel.force_update_all_bone_transforms()
	print("PROBE D1 no-blend phase0 hand_l=", skel.get_bone_global_pose(skel.find_bone("hand_l")).origin)
	ap.seek(0.5 * a.length, true)
	skel.force_update_all_bone_transforms()
	print("PROBE D1 no-blend phase.5 hand_l=", skel.get_bone_global_pose(skel.find_bone("hand_l")).origin)
	# D2: blend 0.05 then seek
	ap.stop()
	ap.play("punch_jab", 0.05, 1.0)
	ap.seek(0.5 * a.length, true)
	skel.force_update_all_bone_transforms()
	print("PROBE D2 blend0.05 phase.5 hand_l=", skel.get_bone_global_pose(skel.find_bone("hand_l")).origin)
	# D3: blend then advance 0.1 s then seek
	ap.stop()
	ap.play("punch_jab", 0.05, 1.0)
	ap.advance(0.1)
	ap.seek(0.5 * a.length, true)
	skel.force_update_all_bone_transforms()
	print("PROBE D3 blend+advance phase.5 hand_l=", skel.get_bone_global_pose(skel.find_bone("hand_l")).origin)
	quit(0)
