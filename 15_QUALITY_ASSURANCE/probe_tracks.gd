extends SceneTree
## Probe 2: why do the GLB clips not move bones? Dumps the AnimationPlayer's
## root_node, every track path, and whether each path resolves to a real node.

func _initialize() -> void:
	await process_frame
	var ps: PackedScene = load("res://02_ASSET_PRODUCTION/assets/boxer_mh.glb")
	var inst: Node = ps.instantiate()
	root.add_child(inst)
	await process_frame
	print("ROOT children:", inst.get_children().map(func(c): return "%s(%s)" % [c.name, c.get_class()]))
	var ap: AnimationPlayer = _find_ap(inst)
	if ap == null:
		print("NO_ANIM_PLAYER"); quit(1); return
	print("AP name=", ap.name, " path=", ap.get_path())
	print("AP root_node=", ap.root_node, " resolves=", ap.get_node_or_null(ap.root_node) != null)
	print("AP anims=", ap.get_animation_list())
	var skel: Skeleton3D = _find_skel(inst)
	print("SKEL path=", skel.get_path() if skel else "none", " bones=", skel.get_bone_count() if skel else 0)
	var a: Animation = ap.get_animation("punch_jab")
	print("ANIM punch_jab len=", a.length, " tracks=", a.get_track_count())
	for i in range(min(a.get_track_count(), 6)):
		var p: NodePath = a.track_get_path(i)
		var node_path := NodePath(str(p).split(":")[0])
		print("  track%d type=%d path=%s node_resolves=%s" % [i, a.track_get_type(i), p, ap.get_node_or_null(node_path) != null])
	# try applying: play + seek, then read a bone
	ap.play("punch_jab", 0.0, 1.0)
	ap.seek(a.length * 0.5, true)
	print("AFTER SEEK hand_l=", skel.get_bone_global_pose(skel.find_bone("hand_l")).origin if skel else "?")
	ap.play("knock_down", 0.0, 1.0)
	ap.seek(ap.get_animation("knock_down").length * 0.6, true)
	print("AFTER SEEK down head=", skel.get_bone_global_pose(skel.find_bone("head")).origin if skel else "?")
	quit(0)


func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r != null:
			return r
	return null


func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r != null:
			return r
	return null
