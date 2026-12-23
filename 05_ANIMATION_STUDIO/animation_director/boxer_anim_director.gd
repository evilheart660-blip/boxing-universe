extends Node3D
class_name BxAnimationDirector
## Owns the AnimationTree for a boxer. Follows the godot-animation skill rules:
## - One owner per property: AnimationPlayer stores the clips, AnimationTree drives them.
## - Drive from gameplay state, not input: set_state() is fed BxFighter.state every tick.
## - Events: Call Method tracks for frame-exact hits (see the hit_landed method track).
## Verify in headless: see 15_QUALITY_ASSURANCE test "anim_states".

signal anim_finished(state: StringName)

var _tree: AnimationTree
var _playback: AnimationNodeStateMachinePlayback
var _player: AnimationPlayer
var _fighter: BxFighter = null
var _source: Node3D = null   ## visual root whose properties the clips animate

const CLIPS: Array[StringName] = [&"idle", &"moving", &"guard", &"punch_jab",
	&"punch_cross", &"punch_hook", &"punch_upper", &"dodge", &"down", &"getup"]
const LOOPS: Array[StringName] = [&"idle", &"moving", &"guard", &"down", &"getup"]
const ONESHOTS: Array[StringName] = [&"punch_jab", &"punch_cross", &"punch_hook",
	&"punch_upper", &"dodge"]

## Route: current state -> which state it can advance to when the clip finishes.
const ROUTE: Dictionary = {
	&"punch_jab": &"idle", &"punch_cross": &"idle", &"punch_hook": &"idle",
	&"punch_upper": &"idle", &"dodge": &"idle",
}


func setup(fighter: BxFighter, visual: Node3D) -> void:
	_fighter = fighter
	_source = visual
	_build()


func _build() -> void:
	# 1. AnimationPlayer owns the keyframed clips.
	_player = AnimationPlayer.new()
	_player.name = "AnimPlayer"
	add_child(_player)
	_create_clips()

	# 2. AnimationTree points at the player and drives its tracks.
	_tree = AnimationTree.new()
	_tree.name = "BoxerTree"
	add_child(_tree)
	_tree.anim_player = _tree.get_path_to(_player)
	# root_node not set: tree_root (AnimationNode) is the modern API; root_node is legacy.

	# 3. State machine as tree_root (build BEFORE enabling the tree: assigning
	# tree_root after active=true left root_animation_node stale, so advance()
	# never processed and playback stayed on "Start"/"idle").
	var sm := AnimationNodeStateMachine.new()
	for c in CLIPS:
		var sn := AnimationNodeAnimation.new()
		sn.animation = c
		sm.add_node(c, sn)
	_tree.tree_root = sm
	_build_transitions(sm)
	_tree.active = true

	# 4. Playback handle.
	_playback = _tree.get("parameters/playback") as AnimationNodeStateMachinePlayback

	# 5. Start at idle and let the state machine settle. Playback reports
	# "Start" until the tree has advanced at least once, so advance here.
	_tree.advance(0.0)
	_playback.start(&"idle")
	_tree.advance(0.01)


func _build_transitions(sm: AnimationNodeStateMachine) -> void:
	# Loop states (idle/moving/guard) are reached with playback.travel(), which
	# teleports when no route exists. Do NOT add ENABLED transitions between
	# them: a null condition is always true, so idle<->moving auto-advances in
	# the same frame and Godot aborts the transition ("looped transitions").
	# Only one-shots auto-return to idle when the clip finishes.
	for from in ONESHOTS:
		var a := AnimationNodeStateMachineTransition.new()
		a.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
		a.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE
		sm.add_transition(from, &"idle", a)
	# down -> getup -> idle sequence when the clips end.
	var g := AnimationNodeStateMachineTransition.new()
	g.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	sm.add_transition(&"down", &"getup", g)
	var r := AnimationNodeStateMachineTransition.new()
	r.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	sm.add_transition(&"getup", &"idle", r)


func _create_clips() -> void:
	# Godot 4: an AnimationPlayer stores clips in an AnimationLibrary; there is
	# no add_animation() on the player itself.
	var lib := AnimationLibrary.new()
	_player.add_animation_library(&"", lib)
	# Clips animate the visual root's transform (bob / lean / wind-up). Every
	# clip carries a real track so the tree never "starts with no Tweeners".
	for c in CLIPS:
		var a := Animation.new()
		var loop: bool = c in LOOPS
		var dur: float = 0.42 if c == &"punch_jab" else 0.6
		a.length = dur
		a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
		var ti := a.add_track(Animation.TYPE_VALUE)
		a.track_set_path(ti, NodePath("%s:position" % _source_path()))
		a.value_track_set_update_mode(ti, Animation.UPDATE_CONTINUOUS)
		if loop:
			a.track_insert_key(ti, 0.0, Vector3(0, 0, 0))
			a.track_insert_key(ti, dur * 0.5, Vector3(0, 0.03, 0))
			a.track_insert_key(ti, dur, Vector3(0, 0, 0))
		else:
			a.track_insert_key(ti, 0.0, Vector3(0, 0, 0))
			a.track_insert_key(ti, dur * 0.35, Vector3(0, 0.02, 0.10))
			a.track_insert_key(ti, dur, Vector3(0, 0, 0))
		lib.add_animation(c, a)


func _source_path() -> String:
	if _source != null and is_instance_valid(_source):
		return str(get_path_to(_source))
	return "."


## Feed the fighter state every tick: 0 IDLE, 1 ATTACK, 2 DODGE, 3 HURT, 4 DOWN, 5 GETUP.
func set_state(fighter_state: int, guard: bool = false, moving: bool = false) -> void:
	if _playback == null:
		return
	var target: StringName = &"idle"
	match fighter_state:
		0:
			target = &"guard" if guard else (&"moving" if moving else &"idle")
		1:
			target = &"punch_jab"
		2:
			target = &"dodge"
		3:
			target = &"idle"
		4:
			target = &"down"
		5:
			target = &"getup"
	_travel_if_different(target)


func _travel_if_different(target: StringName) -> void:
	if _playback.get_current_node() != target:
		# travel() teleports when no route exists (like start), but processes
		# through the state machine properly in headless tests.
		_playback.travel(target)


func get_current_state() -> StringName:
	if _playback:
		return _playback.get_current_node()
	return &""


func get_clip_names() -> Array:
	var out: Array = []
	for c in _player.get_animation_list() if _player else []:
		out.append(c)
	return out
