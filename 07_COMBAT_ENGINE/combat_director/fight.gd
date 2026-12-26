class_name BxFight
extends Node3D
## Builds and runs one fight: arena, two fighters, AI, HUD, round flow.
## Emits finish(result) with {winner, method, rounds}.

signal fight_finished(result: Dictionary)
signal request_pause

const ROUND_TIME := 60.0
const ROUNDS_DEFAULT := 3
const MAX_KD_PER_ROUND := 3

var player: BxFighter
var enemy: BxFighter
var ai: BxAI
var hud: BxHud
var arena: BxArena
var cam: Camera3D
var p_visual: BxBoxerVisual
var e_visual: BxBoxerVisual
var p_anim: BxAnimationDirector
var e_anim: BxAnimationDirector

var player_profile: Dictionary = {}
var enemy_profile: Dictionary = {}
var difficulty: String = "normal"
var arena_style: String = "championship"
var rounds_total: int = ROUNDS_DEFAULT
var round_num: int = 1
var round_time: float = ROUND_TIME
var phase: String = "intro"      ## intro | fight | between | over
var phase_time: float = 0.0
var _t: float = 0.0
var _cam_mode: String = "gameplay"
var _cam_blend: float = 1.0
var _punch_phase: float = 0.0
var _punch_hand: int = -1
var _p_wins: int = 0
var _e_wins: int = 0
var _round_kd_p: int = 0
var _round_kd_e: int = 0
var _paused: bool = false
var pause_layer: CanvasLayer
var _built: bool = false
var audio: BxAudio


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	arena = BxArena.new()
	arena.style = arena_style
	add_child(arena)
	arena.build()

	# camera
	cam = Camera3D.new()
	cam.fov = 52.0
	cam.near = 0.1
	cam.far = 120.0
	add_child(cam)
	cam.position = Vector3(0, 4.2, 9.4)
	cam.look_at(Vector3(0, 1.5, 0), Vector3.UP)
	cam.make_current()

	# player
	player = BxFighter.new()
	player.is_player = true
	player.name = "PlayerFighter"
	player.position = Vector3(0, 0.9, 1.55)
	_apply_profile(player, player_profile, true)
	add_child(player)
	p_visual = BxBoxerVisual.new()
	_apply_look(p_visual, player_profile)
	player.add_child(p_visual)
	p_visual.build()
	p_anim = BxAnimationDirector.new()
	player.add_child(p_anim)
	p_anim.setup(player, p_visual)

	# enemy
	enemy = BxFighter.new()
	enemy.name = "EnemyFighter"
	enemy.position = Vector3(0, 0.9, -1.55)
	_apply_profile(enemy, enemy_profile, false)
	add_child(enemy)
	e_visual = BxBoxerVisual.new()
	_apply_look(e_visual, enemy_profile)
	enemy.add_child(e_visual)
	e_visual.build()
	e_anim = BxAnimationDirector.new()
	enemy.add_child(e_anim)
	e_anim.setup(enemy, e_visual)

	player.opponent = enemy
	enemy.opponent = player

	ai = BxAI.new()
	ai.name = "OpponentAI"
	ai.owner_fighter = enemy
	ai.target = player
	ai.archetype = str(enemy_profile.get("archetype", "balanced"))
	ai.difficulty = difficulty
	add_child(ai)

	hud = BxHud.new()
	add_child(hud)
	hud.build()
	hud.setup(player, enemy, str(player_profile.get("name", "YOU")), str(enemy_profile.get("name", "OPPONENT")), rounds_total)
	hud.punch_pressed.connect(_on_punch_pressed)
	hud.guard_changed.connect(_on_guard_changed)
	hud.dodge_pressed.connect(_on_dodge_pressed)
	hud.jump_pressed.connect(_on_jump_pressed)
	hud.kick_pressed.connect(_on_kick_pressed)
	hud.pause_pressed.connect(_toggle_pause)
	_build_pause_menu()

	player.knocked_down.connect(_on_player_kd)
	enemy.knocked_down.connect(_on_enemy_kd)

	audio = BxAudio.new()
	audio.name = "Audio"
	add_child(audio)
	player.punch_hit.connect(_on_punch_landed)
	enemy.punch_hit.connect(_on_punch_landed)
	audio.on_bell()

	phase = "intro"
	phase_time = 0.0
	hud.show_message("ROUND 1")


func _apply_profile(f: BxFighter, prof: Dictionary, is_p: bool) -> void:
	f.fighter_name = str(prof.get("name", "You" if is_p else "Opponent"))
	f.archetype = str(prof.get("archetype", "balanced"))
	f.power = float(prof.get("power", 1.0))
	f.speed = float(prof.get("speed", 1.0))
	f.chin = float(prof.get("chin", 1.0))
	f.walk_speed = 3.4 * f.speed
	f.reach_bonus = float(prof.get("reach", 1.6)) - 1.6 if not is_p else float(prof.get("reach", 1.6)) - 1.6


func _apply_look(v: BxBoxerVisual, prof: Dictionary) -> void:
	v.skin_color = prof.get("skin", Color(0.72, 0.52, 0.38))
	v.trunks_color = prof.get("trunks", Color(0.82, 0.12, 0.12))
	v.glove_color = prof.get("gloves", Color(0.85, 0.1, 0.1))
	v.hair_color = prof.get("hair", Color(0.1, 0.08, 0.06))
	v.body_scale = 1.0


func _build_pause_menu() -> void:
	pause_layer = CanvasLayer.new()
	pause_layer.layer = 20
	pause_layer.visible = false
	add_child(pause_layer)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.72)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.size = Vector2(1280, 720)
	pause_layer.add_child(bg)
	var title := Label.new()
	title.text = "PAUSED"
	title.position = Vector2(440, 200)
	title.size = Vector2(400, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	pause_layer.add_child(title)
	var resume := Button.new()
	resume.text = "RESUME"
	resume.position = Vector2(490, 310)
	resume.size = Vector2(300, 70)
	resume.pressed.connect(_toggle_pause)
	pause_layer.add_child(resume)
	var quit := Button.new()
	quit.text = "QUIT FIGHT"
	quit.position = Vector2(490, 400)
	quit.size = Vector2(300, 70)
	quit.pressed.connect(func() -> void:
		get_tree().paused = false
		fight_finished.emit({"winner": "none", "method": "quit", "rounds": round_num}))
	pause_layer.add_child(quit)


func _toggle_pause() -> void:
	_paused = not _paused
	pause_layer.visible = _paused
	get_tree().paused = _paused


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and k.keycode == KEY_ESCAPE:
			_toggle_pause()


func _notification(what: int) -> void:
	# Android back button
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _paused:
			get_tree().quit()
		else:
			_toggle_pause()


func _on_punch_pressed(id: String) -> void:
	if phase != "fight" or _paused:
		return
	if player.start_punch(id):
		_punch_hand = 0 if id in ["jab", "hook_l", "uppercut_l", "body_l"] else 1


func _on_guard_changed(holding: bool, body: bool) -> void:
	if phase != "fight" or _paused:
		return
	player.set_guard(holding, body)


func _on_dodge_pressed(dir: int) -> void:
	if phase != "fight" or _paused:
		return
	player.set_dodge(dir)


func _on_jump_pressed() -> void:
	if phase != "fight" or _paused:
		return
	player.start_jump()


func _on_kick_pressed() -> void:
	if phase != "fight" or _paused:
		return
	player.start_kick()


func _on_punch_landed(_target: BxFighter, _damage: float, blocked: bool, punch_id: String) -> void:
	var p := BxPunches.get_punch(punch_id)
	if audio:
		audio.on_punch(p, blocked, not blocked)
	if not blocked:
		_cam_mode = "close"
		if is_inside_tree() and get_tree() != null:
			get_tree().create_timer(0.45).timeout.connect(func() -> void:
				if is_inside_tree() and phase != "over":
					_cam_mode = "gameplay")


func _on_player_kd() -> void:
	if audio:
		audio.on_knockdown()
	_cam_mode = "cinematic"
	_round_kd_e += 1
	if _round_kd_e >= MAX_KD_PER_ROUND:
		_end_fight("enemy", "TKO")


func _on_enemy_kd() -> void:
	if audio:
		audio.on_knockdown()
	_cam_mode = "cinematic"
	_round_kd_p += 1
	if _round_kd_p >= MAX_KD_PER_ROUND:
		_end_fight("player", "TKO")


func _process(delta: float) -> void:
	if _paused:
		return
	_t += delta
	phase_time += delta
	match phase:
		"intro":
			_update_camera(delta)
			_animate_visuals(delta)
			if phase_time > 1.6:
				phase = "fight"
				phase_time = 0.0
				hud.show_message("FIGHT!")
		"fight":
			_update_fight(delta)
		"between":
			_update_camera(delta)
			_animate_visuals(delta)
			if phase_time > 2.2:
				round_num += 1
				round_time = ROUND_TIME
				_round_kd_p = 0
				_round_kd_e = 0
				player.reset_for_round()
				enemy.reset_for_round()
				player.position = Vector3(0, 0.9, 1.55)
				enemy.position = Vector3(0, 0.9, -1.55)
				hud.show_message("ROUND %d" % round_num)
				phase = "intro"
				phase_time = 0.0
		"over":
			_update_camera(delta)
			_animate_visuals(delta)


func _update_fight(delta: float) -> void:
	round_time -= delta
	hud.time_left = round_time
	_update_player_movement(delta)
	_update_camera(delta)
	_animate_visuals(delta)
	# keep fighters in the ring
	_clamp_ring(player)
	_clamp_ring(enemy)
	# punch visual phase
	if player.state == BxFighter.State.ATTACK:
		var total: float = player.current_punch.get("startup", 0.1) + player.current_punch.get("active", 0.06) + player.current_punch.get("recovery", 0.2)
		_punch_phase = clampf(1.0 - player.punch_timer / total, 0.0, 1.0)
	else:
		_punch_phase = 0.0
		_punch_hand = -1
	# HUD message clear
	if phase_time > 0.7 and hud._msg.text == "FIGHT!":
		hud.show_message("")
	# round end
	if round_time <= 0.0:
		_end_round()


func _update_player_movement(delta: float) -> void:
	if player.is_down() or phase != "fight":
		player.velocity.x = 0
		player.velocity.z = 0
		return
	if player.state == BxFighter.State.HURT:
		return
	var mv := hud.get_move_input()
	# camera-relative: up = toward the opponent (-z), right = +x
	var spd := player.walk_speed
	if player.guard_holding:
		spd *= 0.55
	if player.state == BxFighter.State.ATTACK:
		spd *= 0.2
	player.velocity.x = lerpf(player.velocity.x, mv.x * spd, 0.35)
	player.velocity.z = lerpf(player.velocity.z, mv.y * spd, 0.35)


func _clamp_ring(f: BxFighter) -> void:
	var lim := BxArena.RING_HALF - 0.45
	f.position.x = clampf(f.position.x, -lim, lim)
	f.position.z = clampf(f.position.z, -lim, lim)
	f.position.y = BxArena.RING_FLOOR_Y + f.air_y
	# keep fighters from overlapping
	if player and enemy:
		var d := player.global_position - enemy.global_position
		d.y = 0.0
		if d.length() < 0.75 and d.length() > 0.001:
			var push := d.normalized() * (0.75 - d.length()) * 0.5
			player.position += push
			enemy.position -= push


func _animate_visuals(delta: float) -> void:
	# AnimationTree driven state machine: one owner per property.
	# The tree handles the state transitions; we feed the gameplay state.
	if p_anim:
		p_anim.set_state(player.state, player.guard_holding, Vector2(player.velocity.x, player.velocity.z).length() > 0.5)
	if e_anim:
		e_anim.set_state(enemy.state, enemy.guard_holding, Vector2(enemy.velocity.x, enemy.velocity.z).length() > 0.5)
	# Procedural animation for boxer body (arm/leg positions from BxBoxerVisual).
	if p_visual:
		var moving: float = Vector2(player.velocity.x, player.velocity.z).length() / max(0.1, player.walk_speed)
		if player.state == BxFighter.State.JUMP or player.state == BxFighter.State.KICK:
			# scrubbed directly so the authored jump/kick clip tracks gameplay
			p_visual.animate(_t, 0.0, 1.0 if player.state == BxFighter.State.KICK else 0.0, 0 if player.state == BxFighter.State.KICK else -1, false, false, 0.0, 0.0)
			if player.state == BxFighter.State.KICK:
				p_visual.scrub_clip("kick_front", player.kick_phase)
			else:
				p_visual.scrub_clip("jump_air", clampf(player.air_y / 1.1, 0.0, 0.99))
		else:
			p_visual.animate(_t, clampf(moving, 0.0, 1.0), _punch_phase, _punch_hand, player.guard_holding, player.is_down(), 0.0, player.duck_amount)
		p_visual.flash(player.hit_flash)
		if player.state == BxFighter.State.HURT:
			p_visual.set_expression("hurt")
		elif player.health < 30.0:
			p_visual.set_expression("hurt")
		else:
			p_visual.set_expression("normal")
	if e_visual:
		var moving_e: float = Vector2(enemy.velocity.x, enemy.velocity.z).length() / max(0.1, enemy.walk_speed)
		var e_hand := -1
		var e_phase := 0.0
		if enemy.state == BxFighter.State.ATTACK:
			var total: float = enemy.current_punch.get("startup", 0.1) + enemy.current_punch.get("active", 0.06) + enemy.current_punch.get("recovery", 0.2)
			e_phase = clampf(1.0 - enemy.punch_timer / total, 0.0, 1.0)
			e_hand = int(enemy.current_punch.get("hand", 0))
		if enemy.state == BxFighter.State.JUMP or enemy.state == BxFighter.State.KICK:
			if enemy.state == BxFighter.State.KICK:
				e_visual.scrub_clip("kick_front", enemy.kick_phase)
			else:
				e_visual.scrub_clip("jump_air", clampf(enemy.air_y / 1.1, 0.0, 0.99))
		else:
			e_visual.animate(_t, clampf(moving_e, 0.0, 1.0), e_phase, e_hand, enemy.guard_holding, enemy.is_down(), 0.0, enemy.duck_amount)
		e_visual.flash(enemy.hit_flash)
		e_visual.set_expression("hurt" if enemy.state == BxFighter.State.HURT else "normal")


func _update_camera(delta: float) -> void:
	# adaptive camera: broadcast side view during the fight, tighter when close
	var mid := (player.global_position + enemy.global_position) * 0.5
	var sep := player.global_position.distance_to(enemy.global_position)
	var target_pos := Vector3(mid.x * 0.35, 3.9, max(6.6, 5.2 + sep * 1.25))
	if phase == "intro":
		target_pos = Vector3(mid.x * 0.2, 3.2, 7.2)
	elif phase == "between":
		target_pos = Vector3(mid.x * 0.2, 4.6, 8.6)
	elif _cam_mode == "close":
		target_pos = Vector3(mid.x * 0.5, 2.2, 4.2)
	elif _cam_mode == "cinematic":
		target_pos = Vector3(mid.x * 0.5 + 2.6, 1.9, 3.6)
	elif _cam_mode == "broadcast":
		target_pos = Vector3(mid.x * 0.4, 5.2, 8.4)
	cam.position = cam.position.lerp(target_pos, clampf(delta * 2.4, 0.0, 1.0))
	var look := Vector3(mid.x * 0.6, 1.35 + max(player.air_y, enemy.air_y) * 0.4, mid.z * 0.3)
	cam.look_at(look, Vector3.UP)
	_resolve_rope_clip()


## Keep the camera outside the rope volume: if the lens sits between the ring
## floor and the top rope inside the ring square, lift it above ROPE_H + margin
## or push it back outside the square, whichever needs the smaller move.
func _resolve_rope_clip() -> void:
	var p := cam.global_position
	var inside := absf(p.x) < BxArena.RING_HALF and absf(p.z) < BxArena.RING_HALF
	var rope_band: bool = p.y > BxArena.RING_FLOOR_Y and p.y < BxArena.RING_FLOOR_Y + BxArena.ROPE_H + 0.12
	if not (inside and rope_band):
		return
	var up_y := BxArena.RING_FLOOR_Y + BxArena.ROPE_H + 0.20
	var out_x: float = signf(p.x if p.x != 0.0 else 0.5) * (BxArena.RING_HALF + 0.35)
	var out_z: float = signf(p.z if p.z != 0.0 else 0.5) * (BxArena.RING_HALF + 0.35)
	# pick the cheapest exit
	var lift := up_y - p.y
	var push := minf(absf(out_x - p.x), absf(out_z - p.z))
	if lift <= push:
		p.y = up_y
	elif absf(out_x - p.x) <= absf(out_z - p.z):
		p.x = out_x
	else:
		p.z = out_z
	cam.global_position = p


func _end_round() -> void:
	if audio:
		audio.on_bell()
	_cam_mode = "broadcast"
	hud.show_message("ROUND %d END" % round_num)
	if player.health > enemy.health:
		_p_wins += 1
	elif enemy.health > player.health:
		_e_wins += 1
	if round_num >= rounds_total:
		var winner := "draw"
		if _p_wins > _e_wins: winner = "player"
		elif _e_wins > _p_wins: winner = "enemy"
		_end_fight(winner, "DECISION")
		return
	phase = "between"
	phase_time = 0.0


func _end_fight(winner: String, method: String) -> void:
	if phase == "over":
		return
	phase = "over"
	phase_time = 0.0
	player.velocity = Vector3.ZERO
	enemy.velocity = Vector3.ZERO
	player.reset_for_round()
	enemy.reset_for_round()
	ai.set_physics_process(false)
	_cam_mode = "cinematic"
	hud.show_message("KNOCKOUT!" if method == "TKO" else "WINNER: %s" % ("YOU" if winner == "player" else ("DRAW" if winner == "draw" else str(enemy_profile.get("name", "OPPONENT")))))
	fight_finished.emit({"winner": winner, "method": method, "rounds": round_num})
