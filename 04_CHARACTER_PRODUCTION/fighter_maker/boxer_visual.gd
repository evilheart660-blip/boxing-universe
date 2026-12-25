class_name BxBoxerVisual
extends Node3D
## Rigged boxer visual driven by 02_ASSET_PRODUCTION/assets/boxer.glb
## (14.9k tris, 20-bone skeleton: root/hips/spine/chest/neck/head,
## shoulder/upperarm/forearm/hand .L/.R, thigh/shin/foot .L/.R).
## Per-fighter colours come from the profile and are applied to the GLB's named
## materials (BoxerSkin, BoxerShorts, BoxerGlove, BoxerHair, BoxerBoot).
## Animation aims bones at directions in skeleton space (X right, Y up, Z front),
## instead of building box parts procedurally.

const GLB_PATH := "res://02_ASSET_PRODUCTION/assets/boxer_mh.glb"

## Logical bone -> GLB bone name on the MPFB2 game_engine rig (53 bones).
## Keeps the rest of the game on its original left/right naming.
const BONE_ALIAS := {
	"hips": "pelvis", "spine": "spine_01", "chest": "spine_02", "neck": "neck_01",
	"head": "head", "upperarm.L": "upperarm_l", "forearm.L": "lowerarm_l",
	"hand.L": "hand_l", "upperarm.R": "upperarm_r", "forearm.R": "lowerarm_r",
	"hand.R": "hand_r", "thigh.L": "thigh_l", "shin.L": "calf_l",
	"foot.L": "foot_l", "thigh.R": "thigh_r", "shin.R": "calf_r",
	"foot.R": "foot_r",
}

var skin_color: Color = Color(0.72, 0.52, 0.38)
var trunks_color: Color = Color(0.85, 0.12, 0.12)
var glove_color: Color = Color(0.9, 0.1, 0.1)
var hair_color: Color = Color(0.12, 0.09, 0.07)
var shoe_color: Color = Color(0.15, 0.15, 0.18)
var body_scale: float = 1.0
var glove_mat: StandardMaterial3D
var head_idx: MeshInstance3D

var _built: bool = false
var _skel: Skeleton3D
var _model: Node3D
var _mats: Dictionary = {}          # material name -> StandardMaterial3D
var _bone_idx: Dictionary = {}      # bone name -> index
var _parent: Dictionary = {}        # bone name -> parent bone name
var _rest_local: Dictionary = {}    # bone name -> rest local rotation
var _rest_global: Dictionary = {}   # bone name -> rest global rotation
var _dir0: Dictionary = {}          # bone name -> rest bone direction (skeleton space)
var _cur: Dictionary = {}           # bone name -> posed global rotation this frame
var _skin_mat: StandardMaterial3D
var _tinted: bool = false

## child used to define a bone's direction
const DIR_CHILD: Dictionary = {
	"hips": "spine", "spine": "chest", "chest": "neck", "neck": "head",
	"upperarm.L": "forearm.L", "forearm.L": "hand.L",
	"upperarm.R": "forearm.R", "forearm.R": "hand.R",
	"thigh.L": "shin.L", "shin.L": "foot.L",
	"thigh.R": "shin.R", "shin.R": "foot.R",
}


func _ready() -> void:
	build()


func build() -> void:
	if _built:
		return
	_built = true
	var ps: PackedScene = load(GLB_PATH) if ResourceLoader.exists(GLB_PATH) else null
	if ps == null:
		push_warning("BxBoxerVisual: %s missing" % GLB_PATH)
		return
	_model = ps.instantiate()
	_model.name = "BoxerModel"
	add_child(_model)
	_skel = _find_skeleton(_model)
	if _skel == null:
		push_warning("BxBoxerVisual: no Skeleton3D in %s" % GLB_PATH)
		return
	for b in _skel.get_bone_count():
		var n: String = _skel.get_bone_name(b)
		_bone_idx[n] = b
		_rest_local[n] = _skel.get_bone_rest(b).basis.get_rotation_quaternion()
		_rest_global[n] = _skel.get_bone_global_rest(b).basis.get_rotation_quaternion()
		var p := _skel.get_bone_parent(b)
		_parent[n] = "" if p < 0 else _skel.get_bone_name(p)
	# expose the logical names (hand.L, thigh.R, spine, ...) as aliases
	var rev: Dictionary = {}
	for alias in BONE_ALIAS:
		rev[BONE_ALIAS[alias]] = alias
	for alias in BONE_ALIAS:
		var real: String = BONE_ALIAS[alias]
		if _bone_idx.has(real):
			_bone_idx[alias] = _bone_idx[real]
			_rest_local[alias] = _rest_local[real]
			_rest_global[alias] = _rest_global[real]
			var par: String = _parent.get(real, "")
			_parent[alias] = rev.get(par, par)
	for n in DIR_CHILD:
		if _bone_idx.has(n) and _bone_idx.has(DIR_CHILD[n]):
			var a: Vector3 = _skel.get_bone_global_rest(_bone_idx[n]).origin
			var c: Vector3 = _skel.get_bone_global_rest(_bone_idx[DIR_CHILD[n]]).origin
			var d := c - a
			_dir0[n] = d.normalized() if d.length() > 0.0001 else Vector3.UP
	_apply_materials(_model)
	if _bone_idx.has("head"):
		head_idx = _find_mesh_attached_to(_model, "FaceDetail")
	set_expression("normal")
	set_torso_pose(0.0, 0.0, 0.0)
	_tint_materials()


func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null


func _find_mesh_attached_to(n: Node, mesh_name: String) -> MeshInstance3D:
	if n is MeshInstance3D and String(n.name).begins_with(mesh_name):
		return n
	for c in n.get_children():
		var r := _find_mesh_attached_to(c, mesh_name)
		if r != null:
			return r
	return null


func _apply_materials(n: Node) -> void:
	# Keep the GLB's own PBR materials (skin albedo + baked normal + roughness).
	# Only record them so tinting can adjust albedo_color without losing maps.
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for s in mi.get_surface_override_material_count():
			var src := mi.get_active_material(s)
			if src == null:
				continue
			var nm := String(src.resource_name)
			if nm == "":
				continue
			if not _mats.has(nm):
				_mats[nm] = src
	for c in n.get_children():
		_apply_materials(c)


const BASE_SKIN := Color(0.80, 0.63, 0.50)


func _tint_materials() -> void:
	if _tinted:
		return
	_tinted = true
	for nm in _mats:
		var m: BaseMaterial3D = _mats[nm]
		if m == null:
			continue
		if m.albedo_texture != null:
			# texture already holds real skin: apply a per-fighter tint multiplier
			m.albedo_color = Color(
				clampf(skin_color.r / BASE_SKIN.r, 0.62, 1.30),
				clampf(skin_color.g / BASE_SKIN.g, 0.62, 1.30),
				clampf(skin_color.b / BASE_SKIN.b, 0.62, 1.30))
			m.roughness = 0.46
			m.metallic = 0.0
			m.metallic_specular = 0.42
			m.rim_enabled = true
			m.rim = 0.22
			m.rim_tint = 0.55
			_skin_mat = m
		else:
			m.albedo_color = skin_color


## ---------- pose helpers (aim-based, skeleton space) ----------

func _reset_poses() -> void:
	_cur.clear()
	for n in _bone_idx:
		var i: int = _bone_idx[n]
		var r: Transform3D = _skel.get_bone_rest(i)
		_skel.set_bone_pose_rotation(i, _rest_local[n])
		_skel.set_bone_pose_position(i, r.origin)


func _parent_rot(n: String) -> Quaternion:
	var p: String = _parent.get(n, "")
	if p != "" and _cur.has(p):
		return _cur[p]
	if p != "" and _rest_global.has(p):
		return _rest_global[p]
	return Quaternion.IDENTITY


func _set_global_rot(n: String, desired: Quaternion) -> void:
	if not _bone_idx.has(n):
		return
	var local: Quaternion = _parent_rot(n).inverse() * desired
	_skel.set_bone_pose_rotation(_bone_idx[n], local)
	_cur[n] = desired


## Rotate bone from its rest orientation by q (in skeleton space).
func _rot(n: String, q: Quaternion) -> void:
	if not _rest_global.has(n):
		return
	_set_global_rot(n, q * _rest_global[n])


## Point bone's rest direction (rest -> child bone) at dir (skeleton space).
func _aim(n: String, dir: Vector3) -> void:
	if not _dir0.has(n) or not _rest_global.has(n):
		return
	var d: Vector3 = dir.normalized()
	var q: Quaternion = Quaternion(_dir0[n], d)
	_set_global_rot(n, q * _rest_global[n])


func _down(n: String, meters: float) -> void:
	## Move a bone down in skeleton space (parent assumed upright at rest).
	if not _bone_idx.has(n):
		return
	var i: int = _bone_idx[n]
	var base: Vector3 = _skel.get_bone_rest(i).origin
	var delta_local: Vector3 = _parent_rot(n).inverse() * Vector3(0.0, -meters, 0.0)
	_skel.set_bone_pose_position(i, base + delta_local)


## ---------- public API used by fight.gd ----------

func set_torso_pose(lean: float, turn: float, dodge: float) -> void:
	_reset_poses()
	_rot("spine", Quaternion(Vector3.RIGHT, lean))
	_rot("chest", Quaternion(Vector3.RIGHT, lean * 0.5) * Quaternion(Vector3.UP, turn))
	_rot("head", Quaternion(Vector3.UP, -turn * 0.5))
	if absf(dodge) > 0.001:
		_rot("spine", Quaternion(Vector3.BACK, dodge * 0.35) * Quaternion(Vector3.RIGHT, lean))


## Boxing stance + animation.
## t seconds, moving 0..1, punch_phase 0..1, punch_hand 0 left / 1 right / -1,
## guard, down, dodge (-1..1), duck 0..1.
func animate(t: float, moving: float, punch_phase: float, punch_hand: int, guard: bool, down: bool, dodge: float, duck: float) -> void:
	if not _built or _skel == null:
		return
	_tint_materials()
	_reset_poses()

	if down:
		_rot("hips", Quaternion(Vector3.RIGHT, -1.35))
		_rot("spine", Quaternion(Vector3.RIGHT, 0.15))
		_aim("upperarm.L", Vector3(0.55, 0.15, 0.6))
		_aim("upperarm.R", Vector3(-0.55, 0.15, 0.6))
		_aim("forearm.L", Vector3(0.2, -0.4, 0.85))
		_aim("forearm.R", Vector3(-0.2, -0.4, 0.85))
		_aim("thigh.L", Vector3(0.15, 0.2, 1.0))
		_aim("thigh.R", Vector3(-0.15, -0.1, -0.9))
		_aim("shin.L", Vector3(0.1, -0.3, 0.95))
		_aim("shin.R", Vector3(-0.1, 0.5, -0.85))
		_finish()
		return

	var bob := sin(t * 6.0) * 0.02
	var breath := sin(t * 2.2) * 0.5 + 0.5
	# torso: slight forward lean, breathing chest, dodge sway
	_rot("spine", Quaternion(Vector3.RIGHT, 0.10 + bob) * Quaternion(Vector3.BACK, dodge * -0.30))
	_rot("chest", Quaternion(Vector3.RIGHT, 0.05 + 0.02 * breath))
	_rot("head", Quaternion(Vector3.RIGHT, -0.06))

	# duck: drop hips, bend knees
	var squat := duck * 0.32
	if squat > 0.001:
		_down("hips", squat)
	var thigh_dn := -0.35 * duck
	_aim("thigh.L", Vector3(0.08, -1.0, 0.10 + 0.8 * duck))
	_aim("thigh.R", Vector3(-0.08, -1.0, -0.06 + 0.8 * duck))
	_aim("shin.L", Vector3(0.05, -1.0, -0.35 * duck))
	_aim("shin.R", Vector3(-0.05, -1.0, -0.35 * duck))
	# moving: alternate leg swing
	if moving > 0.05:
		var ph := sin(t * 9.0)
		var sw := ph * 0.45 * moving
		_aim("thigh.L", Vector3(0.08, -1.0, 0.10 + sw + thigh_dn * 0.0))
		_aim("thigh.R", Vector3(-0.08, -1.0, -0.06 - sw))
		_aim("shin.L", Vector3(0.05, -1.0, -0.35 * duck + maxf(0.0, -ph) * 0.5 * moving))
		_aim("shin.R", Vector3(-0.05, -1.0, -0.35 * duck + maxf(0.0, ph) * 0.5 * moving))

	# arms: guard / stance
	var s_l := 1.0
	var s_r := -1.0
	var ua_l := Vector3(0.28, -0.80, 0.53)
	var fa_l := Vector3(-0.20, -0.10, 0.97)
	var ua_r := Vector3(-0.28, -0.80, 0.53)
	var fa_r := Vector3(0.20, -0.10, 0.97)
	if guard:
		ua_l = Vector3(0.30, -0.62, 0.72)
		fa_l = Vector3(-0.28, 0.86, 0.42)
		ua_r = Vector3(-0.30, -0.62, 0.72)
		fa_r = Vector3(0.28, 0.86, 0.42)
	# idle sway
	var sway := sin(t * 3.0) * 0.04
	ua_l.y += sway
	ua_r.y -= sway

	# punch: extend the active arm straight forward with slight inward aim
	var ext := smoothstep(0.0, 0.30, punch_phase) * (1.0 - smoothstep(0.60, 1.0, punch_phase))
	if punch_hand == 0:
		ua_l = wdir(ua_l, Vector3(-0.16, 0.06, 1.0 * s_l), ext)
		fa_l = wdir(fa_l, Vector3(-0.06, 0.02, 1.0), ext)
	elif punch_hand == 1:
		ua_r = wdir(ua_r, Vector3(0.16, 0.06, 1.0), ext)
		fa_r = wdir(fa_r, Vector3(0.06, 0.02, 1.0), ext)

	_aim("upperarm.L", ua_l)
	_aim("forearm.L", fa_l)
	_aim("upperarm.R", ua_r)
	_aim("forearm.R", fa_r)
	_finish()


func wdir(a: Vector3, b: Vector3, w: float) -> Vector3:
	return a.normalized().slerp(b.normalized(), clampf(w, 0.0, 1.0))


func _finish() -> void:
	if _skel.has_method("force_update_all_bone_transforms"):
		_skel.force_update_all_bone_transforms()


func set_stance(_v: float) -> void:
	if not _built or _skel == null:
		return
	_reset_poses()
	_aim("upperarm.L", Vector3(0.28, -0.80, 0.53))
	_aim("forearm.L", Vector3(-0.20, -0.10, 0.97))
	_aim("upperarm.R", Vector3(-0.28, -0.80, 0.53))
	_aim("forearm.R", Vector3(0.20, -0.10, 0.97))
	_finish()


func flash(hit: float) -> void:
	if not _built:
		return
	_tint_materials()
	if _skin_mat:
		_skin_mat.albedo_color = skin_color.lerp(Color(1.0, 0.72, 0.72), clampf(hit, 0.0, 1.0))


func set_expression(expr: String) -> void:
	if _skel == null:
		return
	match expr:
		"hurt":
			_rot("head", Quaternion(Vector3.RIGHT, -0.22) * Quaternion(Vector3.BACK, 0.12))
		_:
			_rot("head", Quaternion(Vector3.RIGHT, -0.06))
	_finish()


## Exposed for headless tests (bone-space hand check).
func get_bone_global(name: String) -> Vector3:
	if _skel == null or not _bone_idx.has(name):
		return Vector3.ZERO
	return _skel.get_bone_global_pose(_bone_idx[name]).origin
