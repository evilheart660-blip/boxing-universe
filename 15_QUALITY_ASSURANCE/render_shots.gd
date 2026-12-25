extends SceneTree
## Renders proof frames of the fight scene to PNG (needs a real GPU/GL context,
## run under xvfb-run, not --headless).
##   xvfb-run -a godot --path . -s res://15_QUALITY_ASSURANCE/render_shots.gd

const OUT_DIR := "/tmp/shots"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	fight.phase = "fight"
	# let meshes/materials settle
	for i in 8:
		await process_frame
	# 1) wide broadcast shot
	var cam: Camera3D = fight.cam
	cam.global_position = Vector3(0.0, 2.4, 6.4)
	cam.look_at(Vector3(0.0, 1.35, 0.0), Vector3.UP)
	await _shot("01_wide")
	# 2) close on the player's upper body (face/gloves check)
	cam.global_position = Vector3(0.75, 1.75, 2.05)
	cam.look_at(Vector3(0.0, 1.45, 0.0), Vector3.UP)
	await _shot("02_closeup")
	# 3) mid-punch
	fight.player.start_punch("straight")
	for i in 6:
		await process_frame
	await _shot("03_punch")
	# 4) crowd + ring from the stands
	cam.global_position = Vector3(-6.5, 4.6, 8.5)
	cam.look_at(Vector3(0.0, 1.4, 0.0), Vector3.UP)
	await _shot("04_arena")
	# 5) ropes/posts detail
	cam.global_position = Vector3(3.9, 1.7, 3.9)
	cam.look_at(Vector3(2.6, 1.5, 2.6), Vector3.UP)
	await _shot("05_ropes")
	quit(0)


func _shot(name: String) -> void:
	for i in 4:
		await process_frame
	var img: Image = root.get_viewport().get_texture().get_image()
	var p := "%s/%s.png" % [OUT_DIR, name]
	img.save_png(p)
	print("SHOT ", p, " ", img.get_width(), "x", img.get_height())
