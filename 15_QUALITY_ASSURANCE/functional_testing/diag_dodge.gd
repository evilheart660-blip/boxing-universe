extends SceneTree
## Diagnostic: why does the dodge not move the fighter's position?
## Run: godot --headless --path . -s res://15_QUALITY_ASSURANCE/functional_testing/diag_dodge.gd

func _initialize() -> void:
	var fight_scene = load("res://scenes/fight.tscn")
	var fight: BxFight = fight_scene.instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	fight.difficulty = "normal"
	fight.arena_style = "championship"
	root.add_child(fight)
	if fight.player == null:
		fight._build()

	var p = fight.player
	p.state = BxFighter.State.IDLE
	p.stamina = 100.0
	p.dodge_cooldown = 0.0
	p.dodge_dir = 0
	p.facing_dir = Vector3(0.0, 0.0, 1.0)
	p.rotation.y = 0.0
	var before := p.global_position
	print("DIAG before=", before, " in_tree=", is_instance_valid(p) and p.is_inside_tree())
	p.set_dodge(1)
	print("DIAG after set_dodge: dodge_dir=", p.dodge_dir, " state=", p.state)
	for i in range(35):
		p._physics_process(0.01)
		if i % 5 == 0 or i > 27:
			print("DIAG tick=", i, " state=", p.state, " state_time=", p.state_time, " pos=", p.global_position, " cd=", p.dodge_cooldown, " dir=", p.dodge_dir)
	print("DIAG target=", p._dodge_target, " final_dist=", p.global_position.distance_to(before))
	quit(0)
