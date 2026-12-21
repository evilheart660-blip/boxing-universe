class_name BxBoxerVisual
extends Node3D
## Builds an original, procedural boxer body out of primitives:
## torso, head with a face, arms with gloves, shorts, legs and shoes.
## No external or copyrighted assets. Colours come from the fighter's profile.

var skin_color: Color = Color(0.72, 0.52, 0.38)
var trunks_color: Color = Color(0.85, 0.12, 0.12)
var glove_color: Color = Color(0.9, 0.1, 0.1)
var hair_color: Color = Color(0.12, 0.09, 0.07)
var shoe_color: Color = Color(0.15, 0.15, 0.18)
var body_scale: float = 1.0
var glove_mat: StandardMaterial3D
var torso_idx: MeshInstance3D
var head_idx: MeshInstance3D
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var torso: Node3D
var head: Node3D
var eye_l: MeshInstance3D
var eye_r: MeshInstance3D
var mouth: MeshInstance3D
var _built: bool = false


func _ready() -> void:
	build()


func build() -> void:
	if _built:
		return
	_built = true
	var skin := _mat(skin_color, 0.55)
	var trunks := _mat(trunks_color, 0.6)
	var glove_m := _mat(glove_color, 0.35)
	glove_m.roughness = 0.35
	glove_mat = glove_m
	var hair := _mat(hair_color, 0.8)
	var shoe := _mat(shoe_color, 0.5)
	var white := _mat(Color(0.95, 0.95, 0.95), 0.3)
	var dark := _mat(Color(0.05, 0.05, 0.05), 0.4)

	torso = Node3D.new(); torso.name = "Torso"; add_child(torso)
	# chest + waist (tapered)
	torso_idx = _box(torso, Vector3(0.52 * body_scale, 0.34, 0.30 * body_scale), Vector3(0, 1.30, 0), skin)
	_box(torso, Vector3(0.44 * body_scale, 0.26, 0.27 * body_scale), Vector3(0, 1.07, 0), skin)
	# pecs hint
	_box(torso, Vector3(0.22, 0.14, 0.05), Vector3(-0.13, 1.36, 0.155 * body_scale), skin)
	_box(torso, Vector3(0.22, 0.14, 0.05), Vector3(0.13, 1.36, 0.155 * body_scale), skin)
	# shorts
	_box(torso, Vector3(0.46 * body_scale, 0.26, 0.30 * body_scale), Vector3(0, 0.82, 0), trunks)
	_box(torso, Vector3(0.48 * body_scale, 0.06, 0.32 * body_scale), Vector3(0, 0.93, 0), white)

	# head + face
	head = Node3D.new(); head.name = "Head"; head.position = Vector3(0, 1.62, 0); add_child(head)
	head_idx = _sphere(head, 0.155, Vector3.ZERO, skin)
	_box(head, Vector3(0.30, 0.09, 0.24), Vector3(0, 0.10, -0.01), hair)
	_box(head, Vector3(0.26, 0.14, 0.12), Vector3(0, 0.03, -0.09), hair)
	_box(head, Vector3(0.10, 0.05, 0.05), Vector3(0, -0.05, 0.15), skin)  # nose
	eye_l = _sphere(head, 0.022, Vector3(-0.055, 0.02, 0.135), white)
	eye_r = _sphere(head, 0.022, Vector3(0.055, 0.02, 0.135), white)
	_box(head, Vector3(0.03, 0.03, 0.01), Vector3(-0.055, 0.02, 0.152), dark)
	_box(head, Vector3(0.03, 0.03, 0.01), Vector3(0.055, 0.02, 0.152), dark)
	mouth = _box(head, Vector3(0.08, 0.012, 0.02), Vector3(0, -0.07, 0.14), dark)

	# arms: shoulder pivot at the top so rotation swings the whole arm
	arm_l = _limb("ArmL", Vector3(-0.33 * body_scale, 1.40, 0), skin)
	_box(arm_l, Vector3(0.14, 0.30, 0.14), Vector3(0, -0.17, 0), skin)
	_box(arm_l, Vector3(0.13, 0.28, 0.13), Vector3(0, -0.44, 0.02), skin)
	_box(arm_l, Vector3(0.05, 0.08, 0.05), Vector3(0, -0.60, 0.03), white)
	_box(arm_l, Vector3(0.22, 0.24, 0.22), Vector3(0, -0.76, 0.04), glove_m)

	arm_r = _limb("ArmR", Vector3(0.33 * body_scale, 1.40, 0), skin)
	_box(arm_r, Vector3(0.14, 0.30, 0.14), Vector3(0, -0.17, 0), skin)
	_box(arm_r, Vector3(0.13, 0.28, 0.13), Vector3(0, -0.44, 0.02), skin)
	_box(arm_r, Vector3(0.05, 0.08, 0.05), Vector3(0, -0.60, 0.03), white)
	_box(arm_r, Vector3(0.22, 0.24, 0.22), Vector3(0, -0.76, 0.04), glove_m)

	# legs: hip pivot at the top
	leg_l = _limb("LegL", Vector3(-0.15 * body_scale, 0.78, 0), trunks)
	_box(leg_l, Vector3(0.19, 0.36, 0.21), Vector3(0, -0.19, 0), trunks)
	_box(leg_l, Vector3(0.16, 0.34, 0.17), Vector3(0, -0.52, 0), skin)
	_box(leg_l, Vector3(0.05, 0.18, 0.05), Vector3(0, -0.45, 0.05), white)   # sock stripe
	_box(leg_l, Vector3(0.20, 0.13, 0.34), Vector3(0, -0.74, 0.06), shoe)

	leg_r = _limb("LegR", Vector3(0.15 * body_scale, 0.78, 0), trunks)
	_box(leg_r, Vector3(0.19, 0.36, 0.21), Vector3(0, -0.19, 0), trunks)
	_box(leg_r, Vector3(0.16, 0.34, 0.17), Vector3(0, -0.52, 0), skin)
	_box(leg_r, Vector3(0.05, 0.18, 0.05), Vector3(0, -0.45, 0.05), white)
	_box(leg_r, Vector3(0.20, 0.13, 0.34), Vector3(0, -0.74, 0.06), shoe)

	set_stance(0.0)


func _mat(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _box(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.material_override = m
	parent.add_child(mi)
	return mi


func _sphere(parent: Node3D, r: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	mi.position = pos
	mi.material_override = m
	parent.add_child(mi)
	return mi


func _limb(n: String, pos: Vector3, _m: Material) -> Node3D:
	var n3 := Node3D.new()
	n3.name = n
	n3.position = pos
	add_child(n3)
	return n3


## Boxing stance + animation. `t` seconds, `moving`, `punch_phase` 0..1, `punch_hand` 0/1/-1, `guard`, `down`.
func animate(t: float, moving: float, punch_phase: float, punch_hand: int, guard: bool, down: bool, dodge: float, duck: float) -> void:
	if not _built:
		return
	var bob := sin(t * 6.0) * 0.02
	if down:
		rotation.x = 0.0
		position.y = 0.0
		torso.rotation.x = lerpf(torso.rotation.x, -1.1, 0.2)
		return
	torso.rotation.x = lerpf(torso.rotation.x, -0.06 + bob, 0.2)
	# guard: hands up in front of the face
	var base_y := -0.55
	var guard_l := Vector3(0.5, -0.35, 0.85)
	var guard_r := Vector3(-0.5, -0.35, 0.85)
	if guard:
		guard_l = Vector3(0.15, 0.1, 0.55)
		guard_r = Vector3(-0.15, 0.1, 0.55)
	var arm_l_t := guard_l + Vector3(0.0, sin(t * 3.0) * 0.03, 0.0)
	var arm_r_t := guard_r + Vector3(0.0, sin(t * 3.0 + 1.0) * 0.03, 0.0)
	if punch_hand == 0:
		arm_l_t = Vector3(0.15, -0.55 + 0.65 * punch_phase, 1.15 * punch_phase + 0.25)
	if punch_hand == 1:
		arm_r_t = Vector3(-0.15, -0.55 + 0.65 * punch_phase, 1.15 * punch_phase + 0.25)
	arm_l.rotation = arm_l.rotation.lerp(Vector3(arm_l_t.y, arm_l_t.x * 0.6, arm_l_t.z), 0.45)
	arm_r.rotation = arm_r.rotation.lerp(Vector3(arm_r_t.y, arm_r_t.x * 0.6, arm_r_t.z), 0.45)
	# legs: step with movement, widen in stance, duck squats
	var step := sin(t * 10.0) * 0.25 * moving
	leg_l.rotation.x = lerpf(leg_l.rotation.x, step, 0.3)
	leg_r.rotation.x = lerpf(leg_r.rotation.x, -step, 0.3)
	var squat := duck * 0.14
	leg_l.position.y = 0.78 - squat
	leg_r.position.y = 0.78 - squat
	torso.position.y = -squat
	head.position.y = 1.62 - squat
	head.rotation.y = lerpf(0.0, 0.3, 0.0)
	rotation.z = lerpf(rotation.z, dodge * -0.25, 0.3)


func set_stance(_v: float) -> void:
	if not _built:
		return
	arm_l.rotation = Vector3(-0.55, 0.35, 0.55)
	arm_r.rotation = Vector3(-0.55, -0.35, -0.55)


func flash(hit: float) -> void:
	if not _built or head_idx == null:
		return
	var m := head_idx.material_override as StandardMaterial3D
	if m:
		m.albedo_color = skin_color.lerp(Color(1, 0.75, 0.75), hit)


func set_expression(expr: String) -> void:
	if mouth == null:
		return
	match expr:
		"happy":
			mouth.scale = Vector3(1.0, 1.0, 1.0)
		"hurt":
			mouth.scale = Vector3(0.6, 2.5, 1.0)
		_:
			mouth.scale = Vector3(1.0, 1.0, 1.0)
