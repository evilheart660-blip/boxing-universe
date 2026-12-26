extends SceneTree
## Headless probe for BxBoxerVisual: reports whether the GLB's AnimationPlayer
## is discovered, which clips exist, and how the hand bone moves when clips are
## scrubbed. Gate for "animation is clip-driven, not stuck on one pose".

func _initialize() -> void:
	await process_frame
	var vis := BxBoxerVisual.new()
	vis.skin_color = Color(0.72, 0.52, 0.38)
	root.add_child(vis)
	vis.build()
	await process_frame
	print("PROBE built=", vis._built, " skel=", vis._skel != null,
		" player=", vis._player != null)
	if vis._player != null:
		print("PROBE clips=", vis.get_clip_names().size(), " ", vis.get_clip_names())
		print("PROBE current=", vis._player.current_animation)
	var hand0: Vector3 = vis.get_bone_global("hand.L")
	var head0: Vector3 = vis.get_bone_global("head")
	print("PROBE idle hand=", hand0, " head=", head0)
	vis.scrub_clip("punch_jab", 0.5)
	await process_frame
	var hand1: Vector3 = vis.get_bone_global("hand.L")
	print("PROBE jab50 hand=", hand1, " dz=%.3f dy=%.3f" % [hand1.z - hand0.z, hand1.y - hand0.y])
	vis.scrub_clip("punch_cross", 0.5)
	await process_frame
	var handr: Vector3 = vis.get_bone_global("hand.R")
	print("PROBE cross50 handR=", handr)
	vis.scrub_clip("kick_front", 0.45)
	await process_frame
	var foot: Vector3 = vis.get_bone_global("foot.R")
	var foot0: Vector3 = vis.get_bone_global("foot.L")
	print("PROBE kick footR=", foot, " footL=", foot0, " dy=%.3f" % (foot.y - foot0.y))
	vis.scrub_clip("knock_down", 0.6)
	await process_frame
	print("PROBE down head=", vis.get_bone_global("head"), " hips=", vis.get_bone_global("hips"))
	# legacy entry point used by fight.gd / the functional test
	vis.animate(0.0, 0.0, 0.0, -1, false, false, 0.0, 0.0)
	await process_frame
	var a: Vector3 = vis.get_bone_global("hand.L")
	vis.animate(0.0, 0.0, 0.5, 0, false, false, 0.0, 0.0)
	await process_frame
	var b: Vector3 = vis.get_bone_global("hand.L")
	print("PROBE legacy dz=%.3f (need >0.10)" % (b.z - a.z))
	quit(0)
