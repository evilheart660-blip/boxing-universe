class_name BxBoxerVisual
extends Node3D
## Realistic boxer visual driven by 02_ASSET_PRODUCTION/assets/boxer_mh.glb
## (MPFB2 / MakeHuman CC0 human: 19,158 verts, 36,972 tris, 53-bone game_engine
## rig, real skin albedo + baked normal/roughness maps, 12 authored clips).
##
## Animation is CLIP-DRIVEN. The GLB ships its own AnimationPlayer holding the
## authored clips (idle_guard, footwork, punch_jab/cross/hook/uppercut,
## kick_front, jump_air, dodge_slip, take_hit, knock_down, victory).
## The old procedural bone-aim system is gone: the MPFB2 rest pose is an A-pose,
## so aiming from that rest tangled the arms into a "clinch".

const GLB_PATH := "res://02_ASSET_PRODUCTION/assets/boxer_mh.glb"

## Logical bone -> GLB bone name on the MPFB2 game_engine rig (53 bones).
const BONE_ALIAS := {
	"hips": "pelvis", "spine": "spine_01", "chest": "spine_02", "neck": "neck_01",
	"head": "head", "upperarm.L": "upperarm_l", "forearm.L": "lowerarm_l",
	"hand.L": "hand_l", "upperarm.R": "upperarm_r", "forearm.R": "lowerarm_r",
	"hand.R": "hand_r", "thigh.L": "thigh_l", "shin.L": "calf_l",
	"foot.L": "foot_l", "thigh.R": "thigh_r", "shin.R": "calf_r",
	"foot.R": "foot_r",
}

## Gameplay punch id -> authored clip.
const PUNCH_CLIP := {
	"jab": "punch_jab", "straight": "punch_cross",
	"hook_l": "punch_hook", "hook_r": "punch_hook",
	"uppercut_l": "punch_uppercut", "uppercut_r": "punch_uppercut",
	"body_l": "punch_cross", "body_r": "punch_hook",
}

const BASE_SKIN := Color(0.80, 0.63, 0.50)

var skin_color: Color = Color(0.72, 0.52, 0.38)
var trunks_color: Color = Color(0.85, 0.12, 0.12)
var glove_color: Color = Color(0.9, 0.1, 0.1)
var hair_color: Color = Color(0.12, 0.09, 0.07)
var shoe_color: Color = Color(0.15, 0.15, 0.18)
var body_scale: float = 1.0
var glove_mat: BaseMaterial3D
var head_idx: MeshInstance3D

var _built: bool = false
var _skel: Skeleton3D
var _model: Node3D
var _player: AnimationPlayer
var _src_player: AnimationPlayer   ## the GLB's own player (clips are copied out of it)
var _mats: Dictionary = {}          # material name -> BaseMaterial3D
var _bone_idx: Dictionary = {}      # logical or real bone name -> index
var _rest_global: Dictionary = {}
var _skin_mat: BaseMaterial3D
var _tinted: bool = false
var _clip_now: String = ""
var _down_locked: bool = false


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
		_rest_global[n] = _skel.get_bone_global_rest(b).basis.get_rotation_quaternion()
	for alias in BONE_ALIAS:
		var real: String = BONE_ALIAS[alias]
		if _bone_idx.has(real):
			_bone_idx[alias] = _bone_idx[real]
			_rest_global[alias] = _rest_global[real]
	_apply_materials(_model)
	_tint_materials()
	_src_player = _find_player(_model)
	_build_retargeted_player()
	if _player != null:
		_play_clip("idle_guard", 0.0)
	if _bone_idx.has("head"):
		head_idx = _find_mesh_attached_to(_model, "FaceDetail")


## ---------------------------------------------------------------------------
## Runtime retarget.
## The GLB's own AnimationPlayer stores track paths relative to the GLB root
## ("Human_rig/Skeleton3D:pelvis"), which stop resolving once the model is
## parented under the fighter. Instead of guessing at blends, we copy every clip
## into our own AnimationPlayer whose track paths are rebuilt against the
## Skeleton3D we actually found. Paths then always resolve.
## ---------------------------------------------------------------------------
func _build_retargeted_player() -> void:
	if _src_player == null or _skel == null:
		_player = _src_player
		return
	var skel_path: String = str(get_path_to(_skel))
	_player = AnimationPlayer.new()
	_player.name = "RetargetPlayer"
	# root_node default (".") is this node, so skel_path is correct as built.
	add_child(_player)
	var lib := AnimationLibrary.new()
	var made := 0
	for clip_name in _src_player.get_animation_list():
		var src: Animation = _src_player.get_animation(clip_name)
		if src == null:
			continue
		var dst: Animation = src.duplicate(true)
		for i in dst.get_track_count():
			var tp: NodePath = dst.track_get_path(i)
			var txt := str(tp)
			var colon := txt.rfind(":")
			if colon < 0:
				continue
			var bone := txt.substr(colon + 1)
			dst.track_set_path(i, NodePath(skel_path + ":" + bone))
		lib.add_animation(clip_name, dst)
		made += 1
	_player.add_animation_library(&"", lib)
	# the GLB player must not fight ours for the same bones
	_src_player.active = false
	if made == 0:
		push_warning("BxBoxerVisual: retarget produced 0 clips")
		_player = _src_player


func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null


func _find_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_player(c)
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


## ---------- materials ----------

func _apply_materials(n: Node) -> void:
	# Keep the GLB's own PBR materials (skin albedo + baked normal + roughness);
	# only record them so tinting can adjust albedo without dropping maps.
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var count: int = mi.mesh.get_surface_count() if mi.mesh != null else 0
		for s in count:
			var src := mi.get_active_material(s)
			if src == null:
				continue
			var nm := String(src.resource_name)
			if nm == "":
				nm = "surface%d" % s
			if not _mats.has(nm):
				_mats[nm] = src
	for c in n.get_children():
		_apply_materials(c)


func _tint_base() -> Color:
	return Color(
		clampf(skin_color.r / BASE_SKIN.r, 0.62, 1.30),
		clampf(skin_color.g / BASE_SKIN.g, 0.62, 1.30),
		clampf(skin_color.b / BASE_SKIN.b, 0.62, 1.30))


func _tint_materials() -> void:
	if _tinted:
		return
	_tinted = true
	for nm in _mats:
		var m: BaseMaterial3D = _mats[nm]
		if m == null:
			continue
		if m.albedo_texture != null:
			# texture already holds real skin: per-fighter tint multiplier
			m.albedo_color = _tint_base()
			m.roughness = 0.46
			m.metallic = 0.0
			m.metallic_specular = 0.42
			m.rim_enabled = true
			m.rim = 0.22
			m.rim_tint = 0.55
			_skin_mat = m
		else:
			m.albedo_color = skin_color


## ---------- clip control ----------

func _clip_len(name: String) -> float:
	if _player == null or not _player.has_animation(name):
		return 0.0
	return _player.get_animation(name).length


func _play_clip(name: String, blend: float = 0.12, speed: float = 1.0, restart: bool = false) -> void:
	if _player == null or not _player.has_animation(name):
		return
	if _clip_now == name and _player.is_playing() and not restart:
		return
	_clip_now = name
	_player.play(name, blend, speed)
	if restart:
		_player.seek(0.0, true)


## Scrub a clip to a normalised phase (0..1) and apply the pose immediately.
## Used by the legacy animate() entry point and by headless tests.
func scrub_clip(name: String, phase: float, speed: float = 1.0) -> void:
	if _player == null or not _player.has_animation(name):
		return
	var ln: float = _clip_len(name)
	if _clip_now != name or not _player.is_playing():
		_clip_now = name
		# Hard cut, no blend: a blend blend-in leaves weight 0 until the player
		# advances past the blend time, and a seek() does not advance it. Probe
		# D1-D3 showed the scrubbed pose stayed on the old clip's pose otherwise.
		_player.stop()
		_player.play(name, 0.0, speed)
	else:
		_player.speed_scale = speed
	_player.seek(clampf(phase, 0.0, 0.999) * ln, true)
	if _skel != null and _skel.has_method("force_update_all_bone_transforms"):
		_skel.force_update_all_bone_transforms()


func has_clip(name: String) -> bool:
	return _player != null and _player.has_animation(name)


func get_clip_names() -> Array:
	if _player == null:
		return []
	return _player.get_animation_list()


func get_current_clip() -> String:
	return _clip_now


## Play a punch clip time-scaled so its length matches the gameplay punch.
func play_punch(punch_id: String, total_time: float) -> void:
	var clip: String = PUNCH_CLIP.get(punch_id, "punch_jab")
	var ln: float = _clip_len(clip)
	var speed: float = 1.0
	if ln > 0.01 and total_time > 0.05:
		speed = clampf(ln / total_time, 0.6, 2.6)
	_play_clip(clip, 0.06, speed, true)


## Drive from gameplay state: 0 IDLE 1 ATTACK 2 DODGE 3 HURT 4 DOWN 5 GETUP
func drive(state: int, moving: float, punch_id: String, punch_total: float,
		guard: bool, down: bool, dodge: float) -> void:
	if not _built or _player == null:
		return
	_tint_materials()
	match state:
		1:
			play_punch(punch_id, punch_total)
			return
		2:
			_play_clip("dodge_slip", 0.06, 1.15, true)
			return
		3:
			_play_clip("take_hit", 0.05, 1.25, true)
			return
		4:
			if not _down_locked:
				_down_locked = true
				_play_clip("knock_down", 0.08, 1.0, true)
			return
		5:
			_down_locked = false
			_play_clip("idle_guard", 0.2)
			return
	_down_locked = false
	if down:
		return
	if moving > 0.25:
		_play_clip("footwork", 0.15)
	else:
		_play_clip("idle_guard", 0.18)


## Per-frame entry point used by fight.gd. Scrubs the punch clip by the
## gameplay punch phase so the extension lines up with the hit window;
## otherwise holds footwork / idle_guard.
func animate(t: float, moving: float, punch_phase: float, punch_hand: int,
		guard: bool, down: bool, dodge: float, _duck: float) -> void:
	if not _built or _skel == null:
		return
	_tint_materials()
	if down:
		if not _down_locked:
			_down_locked = true
			scrub_clip("knock_down", 0.35)
		return
	_down_locked = false
	if punch_hand >= 0 and punch_phase > 0.001 and punch_phase < 0.999:
		scrub_clip("punch_jab" if punch_hand == 0 else "punch_cross", punch_phase)
		return
	if dodge > 0.05:
		scrub_clip("dodge_slip", dodge)
		return
	if moving > 0.25:
		scrub_clip("footwork", fposmod(t * 0.7, 1.0))
	else:
		scrub_clip("idle_guard", fposmod(t * 0.22, 1.0))


func set_stance(_v: float) -> void:
	if _player != null:
		scrub_clip("idle_guard", 0.0)


func set_torso_pose(_lean: float, _turn: float, _dodge: float) -> void:
	# Clip-driven: nothing to do. Kept so older callers still compile.
	pass


func wdir(a: Vector3, b: Vector3, w: float) -> Vector3:
	return a.normalized().slerp(b.normalized(), clampf(w, 0.0, 1.0))


func flash(hit: float) -> void:
	if not _built or _skin_mat == null:
		return
	var k: float = clampf(hit, 0.0, 1.0)
	if k <= 0.001:
		_skin_mat.albedo_color = _tint_base()
		return
	_skin_mat.albedo_color = _tint_base().lerp(Color(1.0, 0.72, 0.72), k)


func set_expression(_expr: String) -> void:
	pass


func play_victory() -> void:
	_play_clip("victory", 0.15, 1.0, true)


func play_kick() -> void:
	_play_clip("kick_front", 0.08, 1.35, true)


func play_jump() -> void:
	_play_clip("jump_air", 0.08, 1.6, true)


## Headless helper: step the clip timeline and apply the pose now.
func advance_anim(delta: float) -> void:
	if _player != null and _player.is_playing():
		_player.advance(delta)


## Exposed for headless tests (bone-space position).
func get_bone_global(name: String) -> Vector3:
	if _skel == null or not _bone_idx.has(name):
		return Vector3.ZERO
	return _skel.get_bone_global_pose(_bone_idx[name]).origin
