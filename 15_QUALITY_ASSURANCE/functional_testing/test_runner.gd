extends SceneTree
## Headless test runner. Run: godot --headless --path . -s res://tests/test_runner.gd
## Prints TEST lines and exits non-zero on any failure.

var fails: int = 0
var passes: int = 0


func check(cond: bool, name: String, detail: String = "") -> void:
	if cond:
		passes += 1
		print("TEST PASS  %s %s" % [name, detail])
	else:
		fails += 1
		print("TEST FAIL  %s %s" % [name, detail])


func _initialize() -> void:
	print("TEST START godot=%s" % Engine.get_version_info()["string"])
	# root is NOT inside the tree before the first frame. Without this await, the
	# physics space does not exist and move_and_slide() is a no-op, so every
	# position-based assertion fails (dodge_moves dist=0.00).
	await process_frame
	_test_library()
	_test_roster()
	_test_punch_library()
	await test_fight()
	print("TEST SUMMARY pass=%d fail=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _test_library() -> void:
	var p := BxPunches.get_punch("jab")
	check(p["id"] == "jab", "punch_library_jab", "damage=%s" % str(p["damage"]))
	check(BxPunches.all_ids().size() == 8, "punch_library_count", "n=%d" % BxPunches.all_ids().size())
	# every punch must differ in at least one combat property
	var sig := {}
	for id in BxPunches.all_ids():
		var q := BxPunches.get_punch(id)
		sig["%s|%s|%s|%s|%s|%s|%s" % [q["startup"], q["active"], q["recovery"], q["reach"], q["stamina_cost"], q["damage"], q["counter_vuln"]]] = true
	check(sig.size() == 8, "punch_profiles_distinct", "distinct=%d" % sig.size())


func _test_roster() -> void:
	var r := BxRoster.all()
	check(r.size() == 56, "roster_count", "n=%d" % r.size())
	var names := {}
	var faces := {}
	for f in r:
		names[f["name"]] = true
		faces["%s|%s|%s|%s" % [f["skin"], f["trunks"], f["gloves"], f["hair"]]] = true
	check(names.size() == 56, "roster_unique_names", "unique=%d" % names.size())
	check(faces.size() >= 20, "roster_distinct_looks", "looks=%d" % faces.size())
	var archs := {}
	for f in r:
		archs[f["archetype"]] = true
	check(archs.size() == 7, "roster_archetypes", "n=%d" % archs.size())
	var has_real := false
	for n in names.keys():
		if str(n) in ["Muhammad Ali", "Mike Tyson", "Manny Pacquiao", "Floyd Mayweather"]:
			has_real = true
	check(not has_real, "roster_no_real_boxers")


func _test_punch_library() -> void:
	# punch balance sanity: heavier punches cost more stamina and hit harder
	var jab := BxPunches.get_punch("jab")
	var upp := BxPunches.get_punch("uppercut_r")
	check(upp["damage"] > jab["damage"] and upp["stamina_cost"] > jab["stamina_cost"], "punch_weight_ordering", "jab=%s upp=%s" % [str(jab["damage"]), str(upp["damage"])])
	check(upp["recovery"] > jab["recovery"], "punch_recovery_ordering")
	check(jab["reach"] > upp["reach"], "punch_reach_ordering")


func test_fight() -> void:
	check(root.is_inside_tree(), "root_in_tree_before_tests")
	var fight_scene = load("res://scenes/fight.tscn")
	check(fight_scene != null, "fight_scene_loads")
	if fight_scene == null:
		return
	var fight: BxFight = fight_scene.instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.player_profile["name"] = "YOU"
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	fight.difficulty = "normal"
	fight.arena_style = "championship"
	root.add_child(fight)
	# SceneTree._initialize runs before the root is in the tree, so _ready() may be deferred
	if fight.player == null:
		fight._build()
	check(fight.player != null and fight.enemy != null, "fighters_spawned")
	check(fight.player.opponent == fight.enemy and fight.enemy.opponent == fight.player, "opponents_linked")
	check(fight.ai != null, "ai_attached")
	check(fight.hud != null, "hud_attached")
	check(fight.arena != null, "arena_built")
	check(fight.p_visual != null and fight.e_visual != null and fight.p_visual._built, "visuals_built")
	var vis := fight.p_visual
	check(vis._skel != null and vis._bone_idx.has("hand.L") and vis._bone_idx.has("head") and vis._bone_idx.has("thigh.R"), "visual_glb_skeleton", "bones=%d" % vis._bone_idx.size())
	vis.animate(0.0, 0.0, 0.0, -1, false, false, 0.0, 0.0)
	var h0: Vector3 = vis.get_bone_global("hand.L")
	vis.animate(0.0, 0.0, 0.5, 0, false, false, 0.0, 0.0)
	var h1: Vector3 = vis.get_bone_global("hand.L")
	check(h1.z - h0.z > 0.10, "visual_punch_reach", "dz=%.2f" % (h1.z - h0.z))
	check(fight.p_anim != null and fight.e_anim != null, "anim_directors_attached")
	check(fight.p_anim.get_clip_names().size() == 10, "anim_clips_registered", "n=%d" % fight.p_anim.get_clip_names().size())
	check(str(fight.p_anim.get_current_state()) == "idle", "anim_starts_idle", "state=%s" % str(fight.p_anim.get_current_state()))
	fight.p_anim.set_state(1)  # ATTACK -> punch_jab via travel
	fight.p_anim._tree.advance(0.05)
	check(str(fight.p_anim.get_current_state()) == "punch_jab", "anim_travels_to_punch", "state=%s" % str(fight.p_anim.get_current_state()))
	check(fight.arena.get_node_or_null("Canvas") != null, "arena_canvas")
	check(fight.arena.get_node_or_null("Crowd/Spectators") != null, "arena_crowd_glb", "")
	check(fight.cam != null and fight.cam.current, "camera_current")

	# start the fight instantly, then drive it manually
	fight.phase = "fight"
	fight.phase_time = 0.0
	var start_hp := fight.enemy.health
	# player throws a jab in range
	fight.player.global_position = Vector3(0, 0.9, 1.0)
	fight.enemy.global_position = Vector3(0, 0.9, 0.0)
	var ok := fight.player.start_punch("straight")
	check(ok, "punch_starts")
	check(fight.player.state == BxFighter.State.ATTACK, "state_attack")
	# simulate the punch timeline to completion (startup 0.14 + active 0.06 + recovery 0.26)
	for i in range(60):
		fight.player._physics_process(0.01)
	check(fight.enemy.health < start_hp or fight.enemy.state == BxFighter.State.HURT, "punch_hits_enemy", "enemy_hp=%s" % str(fight.enemy.health))

	# guard blocks
	fight.player.state = BxFighter.State.IDLE
	fight.enemy.health = 100.0
	fight.enemy.state = BxFighter.State.IDLE
	fight.enemy.set_guard(true, false)
	var blocked := fight.enemy.receive_punch(fight.player, 10.0, BxPunches.get_punch("jab"))
	check(blocked, "guard_blocks_head_punch")
	check(fight.enemy.health >= 99.0, "guard_reduces_damage", "hp=%s" % str(fight.enemy.health))
	# body block does not block head punch
	fight.enemy.set_guard(true, true)
	var blocked2 := fight.enemy.receive_punch(fight.player, 10.0, BxPunches.get_punch("jab"))
	check(not blocked2, "body_guard_does_not_block_head")

	# dodge moves sideways -- dodge starts on the next idle tick after set_dodge
	fight.player.state = BxFighter.State.IDLE
	fight.player.stamina = 100.0
	fight.player.dodge_cooldown = 0.0
	fight.player.dodge_dir = 0   # clear any residual
	# ensure facing_dir is set so dodge side vector isn't zero
	fight.player.facing_dir = Vector3(0.0, 0.0, 1.0)
	fight.player.rotation.y = 0.0  # face -Z so right cross = +X
	var before := fight.player.global_position
	fight.player.set_dodge(1)
	check(fight.player.dodge_dir == 1, "dodge_dir_queued", "dodge_dir=%d" % fight.player.dodge_dir)
	# first tick: _update_timers, then _process_idle triggers _start_dodge
	fight.player._physics_process(0.01)
	check(fight.player.state == BxFighter.State.DODGE, "dodge_state_started", "state=%s" % fight.player.state)
	# wait for dodge to complete (DODGE_TIME=0.28s)
	for i in range(60):
		fight.player._physics_process(0.01)
		if fight.player.state == BxFighter.State.IDLE:
			break  # dodge done early
	# dodge should have covered ~1.15 units (DODGE_DIST)
	check(fight.player.global_position.distance_to(before) > 0.5, "dodge_moves", "dist=%.2f" % fight.player.global_position.distance_to(before))

	# stamina drops on punch and regenerates
	fight.player.state = BxFighter.State.IDLE
	fight.player.stamina = 100.0
	fight.player.start_punch("hook_r")
	check(fight.player.stamina < 100.0, "stamina_cost_applied", "stamina=%s" % str(fight.player.stamina))
	fight.player.state = BxFighter.State.IDLE
	for i in range(100):
		fight.player._physics_process(0.01)
	check(fight.player.stamina > 95.0, "stamina_regens", "stamina=%.1f" % fight.player.stamina)

	# AI throws punches over time
	fight.enemy.state = BxFighter.State.IDLE
	fight.enemy.stamina = 100.0
	fight.enemy.global_position = Vector3(0, 0.9, 0.0)
	fight.player.global_position = Vector3(0, 0.9, 1.2)
	fight.ai._think = 0.0
	var seen_attack := false
	for i in range(600):
		fight.ai._physics_process(0.01)
		fight.enemy._physics_process(0.01)
		if fight.enemy.state == BxFighter.State.ATTACK:
			seen_attack = true
	check(seen_attack, "ai_throws_punches")

	# kick: active window lands, blockable by high guard
	fight.player.state = BxFighter.State.IDLE
	fight.enemy.state = BxFighter.State.IDLE
	fight.enemy.global_position = Vector3(0, 0.9, 0.0)
	fight.player.global_position = Vector3(0, 0.9, 1.4)
	fight.enemy.health = 100.0
	fight.enemy.stamina = 100.0
	fight.enemy.set_guard(true, false)   # high guard blocks kicks at 0.25x
	var kick_ok := fight.player.start_kick()
	check(kick_ok, "kick_starts", "state=%s" % fight.player.state)
	check(fight.player.state == BxFighter.State.KICK, "kick_state_kick", "state=%s" % fight.player.state)
	for i in range(60):
		fight.player._physics_process(0.01)
	check(fight.enemy.health >= 99.0 and fight.enemy.health <= 100.0, "high_guard_blocks_kick", "hp=%s" % fight.enemy.health)
	# body block does NOT block kick
	fight.enemy.state = BxFighter.State.IDLE
	fight.enemy.health = 100.0
	fight.enemy.set_guard(true, true)
	kick_ok = fight.player.start_kick()
	check(kick_ok, "kick_starts2")
	for i in range(60):
		fight.player._physics_process(0.01)
	check(fight.enemy.health < 100.0, "kick_past_body_guard", "hp=%s" % fight.enemy.health)

	# jump: vertical velocity up then down to IDLE
	fight.player.state = BxFighter.State.IDLE
	fight.player.stamina = 100.0
	fight.player.air_y = 0.0
	var jk := fight.player.start_jump()
	check(jk, "jump_starts")
	check(fight.player.state == BxFighter.State.JUMP, "jump_state_jump")
	var peak_y := fight.player.air_y
	for i in range(120):
		fight.player._physics_process(0.01)
		if fight.player.air_y > peak_y:
			peak_y = fight.player.air_y
	check(peak_y > 0.5, "jump_gets_air", "peak=%.2f" % peak_y)
	check(fight.player.state == BxFighter.State.IDLE, "jump_lands_idle", "state=%s" % fight.player.state)

	# knockdown -> DOWN state -> getup
	fight.enemy.state = BxFighter.State.IDLE
	fight.enemy.guard_holding = false
	fight.enemy.health = 1.0
	fight.enemy.receive_punch(fight.player, 50.0, BxPunches.get_punch("hook_r"))
	check(fight.enemy.state == BxFighter.State.DOWN, "knockdown_state")
	check(fight.enemy.knockdowns_suffered >= 1, "knockdown_counted")

	# match end + signal
	var got := []
	fight.fight_finished.connect(func(r: Dictionary) -> void: got.append(r))
	fight._end_fight("player", "TKO")
	check(fight.phase == "over", "fight_over_phase")
	check(got.size() == 1 and got[0]["winner"] == "player", "fight_finished_signal")
	check(fight.hud._msg.text.length() > 0, "result_shown")

	# cleanup
	fight.queue_free()


func _process(_delta: float) -> bool:
	return false
