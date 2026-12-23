extends Node3D
class_name BxAnimationDirector
## Owns the AnimationTree for a boxer. Follows godot-animation skill rules:
## - One owner per property: AnimationPlayer stores clips, AnimationTree drives them.
## - Travel from gameplay state, not input: call tree.travel() from BxFighter.state.
## - Events: Call Method tracks for frame-exact hits.
## Integration: set_state() is called by fight.gd each _physics_process tick.

signal anim_finished(state: String)

enum BoxerState {IDLE, MOVING, PUNCH_JAB, PUNCH_CROSS, PUNCH_HOOK, PUNCH_UPPER, GUARD, DODGE, DOWN, GETUP}

var _tree: AnimationTree
var _playback: AnimationNodeStateMachinePlayback
var _player: AnimationPlayer
var _current: BoxerState = BoxerState.IDLE
var _fighter: BxFighter = null

func setup(fighter: BxFighter) -> void:
	_fighter = fighter
	_build()

func _build() -> void:
	# 1. Create AnimationPlayer with all boxer clips.
	_player = AnimationPlayer.new()
	_player.name = "AnimPlayer"
	add_child(_player)
	_create_clips()

	# 2. Create AnimationTree pointing at the player.
	_tree = AnimationTree.new()
	_tree.name = "BoxerTree"
	_tree.anim_player = _player.get_path()
	_tree.active = true
	add_child(_tree)

	# 3. State machine root.
	var sm := AnimationNodeStateMachine.new()
	sm.root_motion_track = ""
	_tree.tree_root = sm
	_build_states(sm)

	# 4. Playback handle.
	_playback = _tree.get("parameters/playback") as AnimationNodeStateMachinePlayback

	# 5. Start at IDLE.
	_tree.travel(&"idle")

	# 6. Connect finished signal.
	_player.animation_finished.connect(_on_anim_finished)

func _create_clips() -> void:
	_add_clip_loop(&"idle", 2.0, [], [])
	_add_clip_loop(&"moving", 0.6, [], [])
	_add_clip_loop(&"guard", 1.0, [], [])
	_add_clip(&"punch_jab", 0.42, [], [])
	_add_clip(&"punch_cross", 0.60, [], [])
	_add_clip(&"punch_hook", 0.48, [], [])
	_add_clip(&"punch_upper", 0.56, [], [])
	_add_clip(&"dodge", 0.28, [], [])
	_add_clip(&"down", 2.0, [], [])
	_add_clip(&"getup", 1.6, [], [])

func _add_clip(name: StringName, duration: float, tracks: Array, values: Array) -> void:
	var a := Animation.new()
	a.length = duration
	a.loop_mode = Animation.LOOP_NONE
	for i in range(tracks.size()):
		var ti := a.add_track(Animation.TYPE_VALUE)
		a.track_set_path(ti, tracks[i])
		a.track_insert_key(ti, 0.0, values[i])
	_player.add_animation(name, a)

func _add_clip_loop(name: StringName, duration: float, tracks: Array, values: Array) -> void:
	var a := Animation.new()
	a.length = duration
	a.loop_mode = Animation.LOOP_LINEAR
	for i in range(tracks.size()):
		var ti := a.add_track(Animation.TYPE_VALUE)
		a.track_set_path(ti, tracks[i])
		a.track_insert_key(ti, 0.0, values[i])
		a.track_insert_key(ti, duration, values[i])
	_player.add_animation(name, a)

func _build_states(sm: AnimationNodeStateMachine) -> void:
	# Add all boxer states.
	var states := [&"idle", &"moving", &"guard",
	               &"punch_jab", &"punch_cross", &"punch_hook", &"punch_upper",
	               &"dodge", &"down", &"getup"]
	for s in states:
		sm.add_node(s, AnimationNodeOneShot.new())

	# Connect transitions. Priority order: higher index = higher priority.
	var conns := [
		[&"idle", &"moving", "", false],
		[&"moving", &"idle", "", false],
		[&"idle", &"guard", "", false],
		[&"guard", &"idle", "", false],
		[&"idle", &"punch_jab", "", false],
		[&"moving", &"punch_jab", "", false],
		[&"guard", &"punch_jab", "", false],
		[&"punch_jab", &"idle", "", false],
		[&"punch_jab", &"punch_cross", "", false],
		[&"punch_cross", &"idle", "", false],
		[&"punch_cross", &"punch_hook", "", false],
		[&"punch_hook", &"idle", "", false],
		[&"punch_hook", &"punch_upper", "", false],
		[&"punch_upper", &"idle", "", false],
		[&"idle", &"dodge", "", false],
		[&"guard", &"dodge", "", false],
		[&"dodge", &"idle", "", false],
		[&"idle", &"down", "", false],
		[&"moving", &"down", "", false],
		[&"punch_jab", &"down", "", false],
		[&"punch_cross", &"down", "", false],
		[&"punch_hook", &"down", "", false],
		[&"punch_upper", &"down", "", false],
		[&"down", &"getup", "", false],
		[&"getup", &"idle", "", false],
	]
	for c in conns:
		sm.add_transition(c[0], c[1], null)

## Called each frame by fight.gd with the current BxFighter.State.
func set_fighter_state(s: int) -> void:
	if _playback == null:
		return
	var node := _playback.get_current_node()
	match s:
		0: _travel_if_different(&"idle")
		1: _travel_if_different(&"punch_jab")
		2: _travel_if_different(&"dodge")
		3: _travel_if_different(&"idle")  # HURT -> brief, go idle
		4: _travel_if_different(&"down")
		5: _travel_if_different(&"getup")

func _travel_if_different(target: StringName) -> void:
	if _playback.get_current_node() != target:
		_tree.travel(target)

func get_current_state() -> StringName:
	if _playback:
		return _playback.get_current_node()
	return &""

func _on_anim_finished(anim_name: StringName) -> void:
	anim_finished.emit(anim_name)
