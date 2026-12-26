class_name BxFighter
extends CharacterBody3D
## A boxer: movement, stamina, guard, dodge, and the punch state machine.
## Used by both the player (input) and the AI (decision) so both obey the same rules.

signal punch_started(punch_id: String, denied: bool)
signal punch_hit(target: BxFighter, damage: float, blocked: bool, punch_id: String)
signal knocked_down
signal got_up
signal kick_hit(target: BxFighter, damage: float, blocked: bool)

enum State {IDLE, ATTACK, DODGE, HURT, DOWN, GETUP, JUMP, KICK}

@export var is_player: bool = false
@export var archetype: String = "balanced"
@export var fighter_name: String = "Boxer"
@export var max_health: float = 100.0
@export var max_stamina: float = 100.0
@export var walk_speed: float = 3.4
@export var turn_speed: float = 8.0
@export var power: float = 1.0
@export var speed: float = 1.0
@export var chin: float = 1.0
@export var reach_bonus: float = 0.0
@export var opponent: BxFighter = null

var health: float = 100.0
var stamina: float = 100.0
var state: State = State.IDLE
var state_time: float = 0.0
var current_punch: Dictionary = {}
var punch_timer: float = 0.0
var punch_landed: bool = false
var guard_holding: bool = false
var guard_type: int = 0            ## 0 = high block, 1 = body block
var guard_stamina_timer: float = 0.0
var dodge_dir: int = 0             ## -1 left, +1 right, 0 none
var kick_landed: bool = false
var kick_phase: float = 0.0
var kick_timer: float = 0.0
var jump_velocity: float = 0.0
var is_airborne: bool = false
var air_y: float = 0.0              ## extra height above the ring floor while jumping
var duck_amount: float = 0.0
var dodge_cooldown: float = 0.0
var hit_flash: float = 0.0
var knockouts: int = 0
var rounds_won: int = 0
var knockdowns_suffered: int = 0
var getup_timer: float = 0.0
var combo_count: int = 0
var combo_timer: float = 0.0
var last_counter_bonus: float = 0.0
var facing_dir: Vector3 = Vector3.FORWARD

const DODGE_TIME := 0.28
const DODGE_STAMINA := 6.0
const DODGE_DIST := 1.15
const HURT_TIME := 0.18
const GETUP_TIME := 1.6
const GUARD_DRAIN := 3.0
const STAMINA_REGEN := 16.0
const STAMINA_REGEN_GUARD := 5.0
const STAMINA_REGEN_REST := 24.0
const KICK_STARTUP := 0.16
const KICK_ACTIVE := 0.08
const KICK_RECOVERY := 0.30
const KICK_REACH := 1.55
const KICK_DAMAGE := 11.0
const KICK_STAMINA := 9.0
const KICK_KNOCKBACK := 0.45
const KICK_HITSTUN := 0.24
const JUMP_GRAVITY := 26.0
const JUMP_VELOCITY := 7.4
const JUMP_STAMINA := 6.0
const KICK_GUARD_CHIP := 1.5
const KICK_GUARD_DRAIN := 6.0
const KICK_HIT_Y := 0.95          ## max height above ring floor at which a kicked target is still hit

var _dodge_origin: Vector3 = Vector3.ZERO
var _dodge_target: Vector3 = Vector3.ZERO
var _dodge_remaining: float = 0.0  ## seconds until dodge finishes


func _ready() -> void:
	health = max_health
	stamina = max_stamina
	add_to_group("bx_fighter")
	if not is_player and opponent == null:
		pass


func _physics_process(delta: float) -> void:
	state_time += delta
	_update_timers(delta)
	match state:
		State.IDLE:
			_process_idle(delta)
		State.ATTACK:
			_process_attack(delta)
		State.DODGE:
			_process_dodge(delta)
		State.HURT:
			if state_time >= HURT_TIME:
				_state(State.IDLE)
		State.DOWN:
			_process_down(delta)
		State.GETUP:
			if state_time >= GETUP_TIME:
				_state(State.IDLE)
				got_up.emit()
		State.JUMP:
			_process_jump(delta)
		State.KICK:
			_process_kick(delta)
	move_and_slide()
	if state == State.DODGE:
		# Position is set by _process_dodge(). move_and_slide() may reset it if
		# the physics body has no valid floor, so cancel velocity to avoid drag.
		velocity = Vector3.ZERO


func _update_timers(delta: float) -> void:
	hit_flash = max(0.0, hit_flash - delta * 4.0)
	dodge_cooldown = max(0.0, dodge_cooldown - delta)
	combo_timer = max(0.0, combo_timer - delta)
	if combo_timer <= 0.0:
		combo_count = 0
	if state != State.ATTACK and state != State.DODGE and state != State.KICK:
		var regen := STAMINA_REGEN
		if guard_holding:
			regen = STAMINA_REGEN_GUARD
		if state == State.DOWN or state == State.GETUP:
			regen = STAMINA_REGEN_REST
		stamina = min(max_stamina, stamina + regen * delta)
	duck_amount = move_toward(duck_amount, 0.0, delta * 4.0)
	# interrupted mid-air (e.g. hit while jumping): let gravity finish the fall
	if state != State.JUMP and air_y > 0.0:
		jump_velocity -= JUMP_GRAVITY * delta
		air_y = max(0.0, air_y + jump_velocity * delta)
		if air_y <= 0.0:
			jump_velocity = 0.0
			is_airborne = false


func _state(s: State) -> void:
	state = s
	state_time = 0.0


func _process_idle(delta: float) -> void:
	# guard drains a little stamina while held
	if guard_holding:
		guard_stamina_timer += delta
		if guard_stamina_timer > 0.5:
			stamina = max(0.0, stamina - GUARD_DRAIN * delta)
			if stamina <= 0.0:
				guard_holding = false
				guard_stamina_timer = 0.0
	else:
		guard_stamina_timer = 0.0

	# face the opponent
	if opponent:
		var to := opponent.global_position - global_position
		to.y = 0.0
		if to.length() > 0.05:
			facing_dir = to.normalized()
			var target_yaw := atan2(facing_dir.x, facing_dir.z)
			rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))

	# pending dodge request from set_dodge(): start it now
	if dodge_dir != 0 and dodge_cooldown <= 0.0:
		_start_dodge(dodge_dir)
		return


func _process_attack(delta: float) -> void:
	punch_timer -= delta
	var startup: float = current_punch.get("startup", 0.1)
	var active: float = current_punch.get("active", 0.06)
	var recovery: float = current_punch.get("recovery", 0.2)
	# active window: try to land
	if punch_timer <= active + recovery and punch_timer > recovery and not punch_landed:
		_try_hit()
	if punch_timer <= 0.0:
		punch_landed = false
		_state(State.IDLE)


func _process_dodge(delta: float) -> void:
	var k: float = clampf(state_time / DODGE_TIME, 0.0, 1.0)
	global_position = _dodge_origin.lerp(_dodge_target, smoothstep(0.0, 1.0, k))
	if k >= 1.0:
		dodge_dir = 0
		_state(State.IDLE)


func _process_jump(delta: float) -> void:
	jump_velocity -= JUMP_GRAVITY * delta
	air_y += jump_velocity * delta
	if air_y <= 0.0:
		air_y = 0.0
		is_airborne = false
		jump_velocity = 0.0
		_state(State.IDLE)


func _process_kick(delta: float) -> void:
	# kick total = startup + active + recovery; count down like a punch
	var total: float = KICK_STARTUP + KICK_ACTIVE + KICK_RECOVERY
	kick_phase = clampf(1.0 - kick_timer / total, 0.0, 1.0)
	if kick_timer <= KICK_ACTIVE + KICK_RECOVERY and kick_timer > KICK_RECOVERY and not kick_landed:
		_try_kick_hit()
	kick_timer -= delta
	if kick_timer <= 0.0:
		kick_landed = false
		_state(State.IDLE)


func _process_down(delta: float) -> void:
	getup_timer -= delta
	if getup_timer <= 0.0:
		_state(State.GETUP)


## ---- actions -------------------------------------------------------------

func start_punch(punch_id: String) -> bool:
	if state != State.IDLE:
		return false
	var p := BxPunches.get_punch(punch_id)
	if stamina < p["stamina_cost"] * 0.5:
		punch_started.emit(punch_id, true)
		return false
	guard_holding = false
	current_punch = p
	punch_landed = false
	punch_timer = p["startup"] + p["active"] + p["recovery"]
	stamina = max(0.0, stamina - p["stamina_cost"])
	_state(State.ATTACK)
	punch_started.emit(punch_id, false)
	return true


## Jump: a real state with vertical velocity, gravity and landing back to IDLE.
## Costs stamina and cannot start while attacking / dodging / hurt / down.
func start_jump() -> bool:
	if state != State.IDLE:
		return false
	if stamina < JUMP_STAMINA:
		return false
	stamina = max(0.0, stamina - JUMP_STAMINA)
	guard_holding = false
	is_airborne = true
	air_y = 0.01
	jump_velocity = JUMP_VELOCITY
	_state(State.JUMP)
	return true


func is_jumping() -> bool:
	return state == State.JUMP


## Kick: own state with startup / active / recovery, reach, damage, stamina.
## Works from the ground and from the air (a jumping kick keeps its air time).
func start_kick() -> bool:
	if state != State.IDLE and state != State.JUMP:
		return false
	if stamina < KICK_STAMINA:
		return false
	stamina = max(0.0, stamina - KICK_STAMINA)
	guard_holding = false
	kick_landed = false
	kick_timer = KICK_STARTUP + KICK_ACTIVE + KICK_RECOVERY
	kick_phase = 0.0
	_state(State.KICK)
	return true


func _try_kick_hit() -> void:
	if opponent == null or opponent.is_down():
		return
	if air_y > KICK_HIT_Y:
		return
	var d := opponent.global_position - global_position
	d.y = 0.0
	if d.length() > KICK_REACH + reach_bonus:
		return
	kick_landed = true
	var blocked := opponent.receive_kick(self, KICK_DAMAGE * power)
	kick_hit.emit(opponent, KICK_DAMAGE * power, blocked)


func receive_kick(attacker: BxFighter, damage: float) -> bool:
	if state == State.DOWN or state == State.GETUP:
		return false
	if state == State.DODGE:
		return false
	if guard_holding and guard_type == 0:
		# high guard absorbs a kick to flat chip damage and drains the blocker
		health = max(0.0, health - KICK_GUARD_CHIP)
		stamina = max(0.0, stamina - KICK_GUARD_DRAIN)
		hit_flash = 0.5
		if health <= 0.0:
			_knock_down()
		return true
	health = max(0.0, health - damage / chin)
	hit_flash = 1.0
	stamina = max(0.0, stamina - 4.0)
	if health <= 0.0:
		_knock_down()
	else:
		_state(State.HURT)
	return false


func set_guard(holding: bool, body: bool = false) -> void:
	if state != State.IDLE:
		return
	guard_holding = holding
	guard_type = 1 if body else 0


func set_dodge(dir: int) -> void:
	if state != State.IDLE or dodge_cooldown > 0.0:
		return
	if stamina < DODGE_STAMINA:
		return
	dodge_dir = dir
	# Do NOT set dodge_cooldown here -- the caller (test or gameplay) manages it.
	# _process_idle will start the dodge on the next idle tick when
	# dodge_dir != 0 and dodge_cooldown <= 0.0.


func _start_dodge(dir: int) -> void:
	stamina = max(0.0, stamina - DODGE_STAMINA)
	guard_holding = false
	dodge_dir = dir
	dodge_cooldown = DODGE_TIME + 0.25   # cooldown only set when dodge actually starts
	var right := Vector3(-facing_dir.z, 0.0, facing_dir.x)
	_dodge_origin = global_position
	_dodge_target = global_position + right * float(dir) * DODGE_DIST
	_state(State.DODGE)


func _try_hit() -> void:
	if opponent == null or opponent.is_down():
		return
	if opponent.global_position.distance_to(global_position) > current_punch.get("reach", 1.2) + reach_bonus:
		return
	punch_landed = true
	var dmg: float = current_punch.get("damage", 5.0) * power
	var blocked := opponent.receive_punch(self, dmg, current_punch)
	punch_hit.emit(opponent, dmg, blocked, current_punch.get("id", ""))


## Called on the defender. Returns true if the punch was blocked.
func receive_punch(attacker: BxFighter, damage: float, punch: Dictionary) -> bool:
	if state == State.DOWN or state == State.GETUP:
		return false
	# dodging away from the punch's side?
	if state == State.DODGE:
		return false
	var target_is_body: bool = int(punch.get("target", 0)) == 1
	var blocked := false
	if guard_holding:
		if target_is_body and guard_type == 1:
			blocked = true
		elif not target_is_body and guard_type == 0:
			blocked = true
	if blocked:
		var gd: float = punch.get("guard_damage", 1.0)
		health = max(0.0, health - gd * 0.5)
		stamina = max(0.0, stamina - gd)
		hit_flash = 0.5
		if health <= 0.0:
			_knock_down()
		return true
	# counter bonus: attacker is vulnerable during their recovery
	var counter_mult := 1.0
	if attacker != null and attacker.state == State.ATTACK and attacker.punch_timer < attacker.current_punch.get("recovery", 0.2):
		counter_mult = 1.25
	damage = damage * counter_mult / chin
	health = max(0.0, health - damage)
	hit_flash = 1.0
	stamina = max(0.0, stamina - 3.0)
	if health <= 0.0:
		_knock_down()
	else:
		_state(State.HURT)
	return false


func _knock_down() -> void:
	state = State.DOWN
	state_time = 0.0
	getup_timer = GETUP_TIME
	guard_holding = false
	knockdowns_suffered += 1
	state_time = 0.0
	knocked_down.emit()


func is_down() -> bool:
	return state == State.DOWN or state == State.GETUP


func reset_for_round() -> void:
	air_y = 0.0
	is_airborne = false
	jump_velocity = 0.0
	health = max_health
	stamina = max_stamina
	guard_holding = false
	knockdowns_suffered = 0
	_state(State.IDLE)
