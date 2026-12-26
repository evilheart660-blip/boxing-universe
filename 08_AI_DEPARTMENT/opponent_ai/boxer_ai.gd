class_name BxAI
extends Node
## Opposite corner brain. Drives a BxFighter through the same public API the
## player uses, so the AI obeys the same reach, stamina and cooldown rules.

@export var owner_fighter: BxFighter
@export var target: BxFighter
@export var archetype: String = "balanced"
@export var difficulty: String = "normal"

const DIFFICULTY := {
	"easy":   {"reaction": 0.55, "aggression": 0.35, "defense": 0.20, "accuracy": 0.55, "combo": 0.15, "stamina_care": 0.3},
	"normal": {"reaction": 0.38, "aggression": 0.55, "defense": 0.40, "accuracy": 0.72, "combo": 0.40, "stamina_care": 0.5},
	"hard":   {"reaction": 0.26, "aggression": 0.72, "defense": 0.60, "accuracy": 0.85, "combo": 0.65, "stamina_care": 0.7},
	"expert": {"reaction": 0.18, "aggression": 0.85, "defense": 0.80, "accuracy": 0.94, "combo": 0.85, "stamina_care": 0.9},
}
const ARCHETYPES := {
	"technical":     {"range": 1.45, "combo": 1.1, "power": 0.9, "defense": 1.2},
	"pressure":      {"range": 1.05, "combo": 1.2, "power": 1.0, "defense": 0.8},
	"counterpuncher": {"range": 1.35, "combo": 0.9, "power": 1.1, "defense": 1.3},
	"defensive":     {"range": 1.5, "combo": 0.8, "power": 0.9, "defense": 1.4},
	"power":          {"range": 1.2, "combo": 0.8, "power": 1.35, "defense": 0.9},
	"balanced":      {"range": 1.3, "combo": 1.0, "power": 1.0, "defense": 1.0},
	"combos":        {"range": 1.1, "combo": 1.5, "power": 0.95, "defense": 0.9},
}

var _think: float = 0.0
var _combo_left: int = 0
var _combo_gap: float = 0.0
var _block_until: float = 0.0
var _rng := RandomNumberGenerator.new()
var _seen_punch: String = ""
var _last_player_punch_time: float = 0.0
var _clock: float = 0.0
var _strafe_dir: float = 1.0
var _strafe_timer: float = 0.0
var _hit_reaction: float = 0.0
var _recent_player: Array = []
var _avoid: Dictionary = {}


func _ready() -> void:
	_rng.randomize()
	_think = _rng.randf_range(0.1, 0.4)


func _physics_process(delta: float) -> void:
	if owner_fighter == null or target == null:
		return
	_clock += delta
	if owner_fighter.is_down() or target.is_down():
		owner_fighter.velocity = Vector3.ZERO
		return
	if target.health <= 0.0:
		return

	var d := _profile()
	var dist := owner_fighter.global_position.distance_to(target.global_position)
	var to_target := target.global_position - owner_fighter.global_position
	to_target.y = 0.0
	var dir_to := to_target.normalized() if to_target.length() > 0.01 else Vector3.FORWARD
	var desired_range: float = ARCHETYPES[archetype]["range"]

	# ---- movement: close to the desired range, strafe otherwise
	_strafe_timer -= delta
	if _strafe_timer <= 0.0:
		_strafe_timer = _rng.randf_range(0.7, 1.8)
		_strafe_dir = -_strafe_dir
	var strafe := Vector3(-dir_to.z, 0.0, dir_to.x) * _strafe_dir
	var desired_vel := Vector3.ZERO
	if dist > desired_range + 0.18:
		desired_vel = dir_to * owner_fighter.walk_speed
	elif dist < desired_range - 0.22:
		desired_vel = -dir_to * owner_fighter.walk_speed * 0.8
	else:
		desired_vel = strafe * owner_fighter.walk_speed * 0.35
	owner_fighter.velocity.x = lerpf(owner_fighter.velocity.x, desired_vel.x, 0.25)
	owner_fighter.velocity.z = lerpf(owner_fighter.velocity.z, desired_vel.z, 0.25)

	# ---- perceive the player's punch
	if target.state == BxFighter.State.ATTACK and target.current_punch.size() > 0:
		var pid: String = str(target.current_punch.get("id", ""))
		if pid != _seen_punch:
			_seen_punch = pid
			_last_player_punch_time = _clock
			_recent_player.append(_clock)
			while _recent_player.size() > 6:
				_recent_player.pop_front()
			# decide to defend, with a reaction delay
			if _rng.randf() < d["defense"] * ARCHETYPES[archetype]["defense"]:
				var roll := _rng.randf()
				if roll < 0.45:
					owner_fighter.set_guard(true, int(target.current_punch.get("target", 0)) == 1)
					_block_until = _clock + _rng.randf_range(0.25, 0.5)
				elif roll < 0.75:
					owner_fighter.set_dodge(1 if _rng.randf() < 0.5 else -1)
	else:
		_seen_punch = ""

	if _clock < _block_until:
		owner_fighter.set_guard(true, owner_fighter.guard_type == 1)
	else:
		owner_fighter.set_guard(false)

	# ---- attack decisions
	_think -= delta
	if _think > 0.0:
		return
	_think = d["reaction"] * _rng.randf_range(0.7, 1.4)

	# respect stamina
	if owner_fighter.stamina < 12.0 + d["stamina_care"] * 20.0:
		return

	# avoid repeating the same punch too often
	for k in _avoid.keys():
		_avoid[k] = max(0, _avoid[k] - 1)

	if _combo_left > 0 and dist <= 1.5:
		_combo_left -= 1
		_throw_from_range(dist, d)
		return

	if _rng.randf() > d["aggression"] * (0.6 + 0.4 * ARCHETYPES[archetype]["combo"]):
		return

	_combo_left = 0
	if _rng.randf() < d["combo"] * ARCHETYPES[archetype]["combo"] and dist <= 1.35:
		_combo_left = _rng.randi_range(1, 3)
	_throw_from_range(dist, d)


func _throw_from_range(dist: float, d: Dictionary) -> void:
	var opts: Array = []
	if dist <= 1.5:
		opts = ["jab", "straight", "hook_l", "hook_r", "uppercut_l", "uppercut_r", "body_l", "body_r"]
	elif dist <= 1.85:
		opts = ["jab", "straight", "hook_l", "hook_r"]
	else:
		opts = ["jab", "straight"]
	opts = opts.filter(func(p: String) -> bool: return _avoid.get(p, 0) <= 0)
	if opts.is_empty():
		return
	var pick: String = opts[_rng.randi() % opts.size()]
	# accuracy gate
	if _rng.randf() > d["accuracy"]:
		pick = "jab" if _rng.randf() < 0.5 else "straight"
	if pick == "kick":
		if owner_fighter.start_kick():
			_avoid["kick"] = _rng.randi_range(3, 5)
		return
	if pick == "kick":
		if owner_fighter.start_kick():
			_avoid["kick"] = _rng.randi_range(3, 5)
		return
	if owner_fighter.start_punch(pick):
		_avoid[pick] = _rng.randi_range(2, 4)
		# a combo follows with a short gap
		if _combo_left > 0:
			_think = 0.12


func _profile() -> Dictionary:
	return DIFFICULTY.get(difficulty, DIFFICULTY["normal"])
