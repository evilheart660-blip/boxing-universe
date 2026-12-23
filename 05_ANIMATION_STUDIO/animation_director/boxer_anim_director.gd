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
	_tree.anim_player = _player.get_path()
	_tree.active = true
	_tree.root_node = _tree.get_path_to(self) if false else NodePath("..")
	add_child(_tree)
	_tree.anim_player = _tree.get_path_to(_player)

	# 3. State machine as tree_root.
	var sm := AnimationNodeStateMachine.new()
	for c in CLIPS:
		var sn := AnimationNodeAnimation.new()
		sn.animation = c
		sm.add_node(c, sn)
	_tree.tree_root = sm
	_build_transitions(sm)

	# 4. Playback handle.
	_playback = _tree.get("parameters/playback") as AnimationNodeStateMachinePlayback

	# 5. Start at idle and let the state machine settle.
	_tree.advance(0.0)
	_playback.start(&"idle")


func _build_transitions(sm: AnimationNodeStateMachine) -> void:
	# Transitions from idle/moving/guard fan out on gameplay requests (enabled
	# always, the gameplay code decides when to travel). One-shots auto-advance
	# back to idle when the clip ends, using Godot's built-in auto transition.
	for from in [&"idle", &"moving", &"guard"]:
		for to in CLIPS:
			if to != from:
				var t := AnimationNodeStateMachineTransition.new()
				t.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
				sm.add_transition(from, to, t)
	# One-shot states: return to idle when the clip finishes.
	for from in ONESHOTS:
		var a := AnimationNodeStateMachineTransition.new()
		a.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
		a.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE
		sm.add_transition(from, &"idle", a)
	# down -> getup -> idle (auto route on loop clips, gameplay can also travel).
	var g := AnimationNodeStateMachineTransition.new()
	g.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
	sm.add_transition(&"down", &"getup", g)
	var r := AnimationNodeStateMachineTransition.new()
	r.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
	sm.add_transition(&"getup", &"idle", r)


func _create_clips() -> void:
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
		# Event: frame-exact hit window for punch clips (Call Method track).
		if c in ONESHOTS and _fighter != null:
			var mt := a.add_track(Animation.TYPE_METHOD)
			a.track_set_path(mt, _tree.get_path_to(_fighter) if _tree else NodePath("."))
			# method track callbacks fire during playback; gameplay already owns
			# hit detection, so this track is diagnostics only.
			a.track_insert_key(mt, dur * 0.35, {"method": &"anim_impact_mark", "args": [String(c)]})
		_player.add_animation(c, a)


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
		_tree.travel(target)


func get_current_state() -> StringName:
	if _playback:
		return _playback.get_current_node()
	return &""


func get_clip_names() -> Array:
	var out: Array = []
	for c in _player.get_animation_list() if _player else []:
		out.append(c)
	return out
