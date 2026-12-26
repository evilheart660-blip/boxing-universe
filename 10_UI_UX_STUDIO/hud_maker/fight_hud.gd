class_name BxHud
extends CanvasLayer
## Fight HUD: fighter health/stamina, round + timer, knockdown dots,
## virtual joystick and multitouch punch/defence buttons.

signal punch_pressed(punch_id: String)
signal guard_changed(holding: bool, body: bool)
signal dodge_pressed(dir: int)
signal jump_pressed
signal kick_pressed
signal pause_pressed
signal hand_toggled(right_hand: bool)

var player_fighter: BxFighter
var enemy_fighter: BxFighter
var player_name: String = "YOU"
var enemy_name: String = "OPPONENT"
var round_num: int = 1
var round_total: int = 3
var time_left: float = 60.0

var _p_hp: ProgressBar
var _p_st: ProgressBar
var _e_hp: ProgressBar
var _e_st: ProgressBar
var _timer_lbl: Label
var _round_lbl: Label
var _p_name: Label
var _e_name: Label
var _p_dots: Label
var _e_dots: Label
var _msg: Label
var _joy: Control
var _joy_knob: Panel
var _joy_center: Vector2
var _joy_radius: float = 90.0
var _joy_active: int = -1
var _joy_vec: Vector2 = Vector2.ZERO
var _hand_right: bool = false
var _hand_btn: TouchScreenButton
var _guard_btn: TouchScreenButton
var _punch_btns: Dictionary = {}
var _right_cluster: Control
var _left_cluster: Control
var _built: bool = false


func _ready() -> void:
	build()


func build() -> void:
	if _built:
		return
	_built = true
	layer = 10
	_build_top()
	_build_joystick()
	_build_punches()
	_build_misc()


func setup(pp: BxFighter, ee: BxFighter, pname: String, ename: String, rounds: int) -> void:
	player_fighter = pp
	enemy_fighter = ee
	player_name = pname
	enemy_name = ename
	round_total = rounds
	if _p_name: _p_name.text = pname
	if _e_name: _e_name.text = ename


func _bar(root: Control, pos: Vector2, size: Vector2, col: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.position = pos
	b.size = size
	b.show_percentage = false
	b.min_value = 0
	b.max_value = 100
	b.value = 100
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.05, 0.08, 0.85)
	bg.corner_radius_top_left = 4; bg.corner_radius_top_right = 4
	bg.corner_radius_bottom_left = 4; bg.corner_radius_bottom_right = 4
	b.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	fill.corner_radius_top_left = 4; fill.corner_radius_top_right = 4
	fill.corner_radius_bottom_left = 4; fill.corner_radius_bottom_right = 4
	b.add_theme_stylebox_override("fill", fill)
	root.add_child(b)
	return b


func _lbl(root: Control, text: String, pos: Vector2, size: Vector2, fsize: int = 22, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = size
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", Color(0.96, 0.96, 0.98))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	root.add_child(l)
	return l


func _build_top() -> void:
	var top := Control.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.size = Vector2(1280, 130)
	add_child(top)
	_p_name = _lbl(top, player_name, Vector2(30, 8), Vector2(300, 30), 22)
	_e_name = _lbl(top, enemy_name, Vector2(950, 8), Vector2(300, 30), 22, HORIZONTAL_ALIGNMENT_RIGHT)
	_p_hp = _bar(top, Vector2(30, 40), Vector2(470, 26), Color(0.9, 0.18, 0.18))
	_e_hp = _bar(top, Vector2(780, 40), Vector2(470, 26), Color(0.9, 0.18, 0.18))
	_p_st = _bar(top, Vector2(30, 70), Vector2(470, 12), Color(0.95, 0.78, 0.15))
	_e_st = _bar(top, Vector2(780, 70), Vector2(470, 12), Color(0.95, 0.78, 0.15))
	_round_lbl = _lbl(top, "ROUND 1", Vector2(540, 8), Vector2(200, 34), 24, HORIZONTAL_ALIGNMENT_CENTER)
	_timer_lbl = _lbl(top, "60", Vector2(540, 42), Vector2(200, 54), 44, HORIZONTAL_ALIGNMENT_CENTER)
	_p_dots = _lbl(top, "", Vector2(30, 92), Vector2(470, 26), 18)
	_e_dots = _lbl(top, "", Vector2(780, 92), Vector2(470, 26), 18, HORIZONTAL_ALIGNMENT_RIGHT)
	_msg = _lbl(top, "", Vector2(340, 170), Vector2(600, 120), 64, HORIZONTAL_ALIGNMENT_CENTER)
	_msg.add_theme_color_override("font_color", Color(1, 0.9, 0.3))
	_msg.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_msg.add_theme_constant_override("outline_size", 10)


func _build_joystick() -> void:
	_joy = Control.new()
	_joy.position = Vector2(40, 720 - 40 - 260)
	_joy.size = Vector2(260, 260)
	add_child(_joy)
	var base := Panel.new()
	base.size = Vector2(200, 200)
	base.position = Vector2(30, 30)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.10)
	sb.border_color = Color(1, 1, 1, 0.28)
	sb.set_border_width_all(2)
	sb.corner_radius_top_left = 100; sb.corner_radius_top_right = 100
	sb.corner_radius_bottom_left = 100; sb.corner_radius_bottom_right = 100
	base.add_theme_stylebox_override("panel", sb)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy.add_child(base)
	_joy_knob = Panel.new()
	_joy_knob.size = Vector2(90, 90)
	_joy_knob.position = Vector2(85, 85)
	var ksb := StyleBoxFlat.new()
	ksb.bg_color = Color(1, 1, 1, 0.35)
	ksb.corner_radius_top_left = 45; ksb.corner_radius_top_right = 45
	ksb.corner_radius_bottom_left = 45; ksb.corner_radius_bottom_right = 45
	_joy_knob.add_theme_stylebox_override("panel", ksb)
	_joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy.add_child(_joy_knob)
	_joy_center = Vector2(130, 130)
	_joy.gui_input.connect(_on_joy_input)


func _on_joy_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_joy_active = 0
			_update_joy(mb.position)
		else:
			_joy_active = -1
			_joy_vec = Vector2.ZERO
			_joy_knob.position = Vector2(85, 85)
	elif event is InputEventMouseMotion and _joy_active >= 0:
		var mm := event as InputEventMouseMotion
		_update_joy(mm.position)


func _update_joy(pos: Vector2) -> void:
	var v := (pos - _joy_center) / _joy_radius
	v = v.limit_length(1.0)
	_joy_vec = v
	_joy_knob.position = Vector2(85, 85) + v * _joy_radius


func get_move_input() -> Vector2:
	var v := _joy_vec
	# keyboard fallback (desktop/test)
	var kb := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down"))
	if kb.length() > 0.1:
		v = kb
	return v


func _mk_button(text: String, pos: Vector2, radius: float, col: Color) -> TouchScreenButton:
	var b := TouchScreenButton.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	b.shape = shape
	b.position = pos
	b.passby_press = false
	var pr := Polygon2D.new()
	pr.polygon = PackedVector2Array()
	var pts := PackedVector2Array()
	for i in range(24):
		var a := TAU * float(i) / 24.0
		pts.append(Vector2(cos(a), sin(a)) * radius)
	pr.polygon = pts
	pr.color = col
	b.add_child(pr)
	var l := Label.new()
	l.text = text
	l.size = Vector2(radius * 2, radius * 2)
	l.position = Vector2(-radius, -radius)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	return b


func _build_punches() -> void:
	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)

	# right cluster (primary hand)
	var cluster := Control.new()
	cluster.position = Vector2(1280 - 420, 720 - 420)
	cluster.size = Vector2(420, 420)
	cluster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cluster)
	_right_cluster = cluster

	var defs := [
		["JAB", Vector2(70, 300), 52, Color(0.2, 0.5, 0.9, 0.55)],
		["STR", Vector2(180, 320), 52, Color(0.2, 0.5, 0.9, 0.55)],
		["HOOK", Vector2(300, 300), 56, Color(0.85, 0.3, 0.15, 0.55)],
		["UPP", Vector2(120, 190), 52, Color(0.85, 0.3, 0.15, 0.55)],
		["BODY", Vector2(250, 190), 52, Color(0.6, 0.2, 0.7, 0.55)],
		["L/R", Vector2(370, 180), 40, Color(0.9, 0.8, 0.2, 0.55)],
	]
	for d in defs:
		var b := _mk_button(d[0], d[1], d[2], d[3])
		cluster.add_child(b)
		_punch_btns[d[0]] = b
	_hand_btn = _punch_btns["L/R"]
	_hand_btn.pressed.connect(func() -> void:
		_hand_right = not _hand_right
		_hand_btn.get_child(1).text = "R" if _hand_right else "L"
		hand_toggled.emit(_hand_right))
	_punch_btns["JAB"].pressed.connect(func() -> void: punch_pressed.emit("jab"))
	_punch_btns["STR"].pressed.connect(func() -> void: punch_pressed.emit("straight"))
	_punch_btns["HOOK"].pressed.connect(func() -> void: punch_pressed.emit("hook_r" if _hand_right else "hook_l"))
	_punch_btns["UPP"].pressed.connect(func() -> void: punch_pressed.emit("uppercut_r" if _hand_right else "uppercut_l"))
	_punch_btns["BODY"].pressed.connect(func() -> void: punch_pressed.emit("body_r" if _hand_right else "body_l"))

	# left cluster: guard + dodges
	var lc := Control.new()
	lc.position = Vector2(40, 720 - 40 - 260 - 150)
	lc.size = Vector2(260, 150)
	lc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(lc)
	_left_cluster = lc
	var g := _mk_button("GUARD", Vector2(210, 80), 54, Color(0.15, 0.6, 0.35, 0.55))
	lc.add_child(g)
	_guard_btn = g
	g.pressed.connect(func() -> void: guard_changed.emit(true, false))
	g.released.connect(func() -> void: guard_changed.emit(false, false))
	var dl := _mk_button("<", Vector2(30, 40), 38, Color(0.4, 0.4, 0.5, 0.5))
	lc.add_child(dl)
	dl.pressed.connect(func() -> void: dodge_pressed.emit(-1))
	var dr := _mk_button(">", Vector2(110, 40), 38, Color(0.4, 0.4, 0.5, 0.5))
	lc.add_child(dr)
	dr.pressed.connect(func() -> void: dodge_pressed.emit(1))
	# jump + kick (real fighter states, wired in fight.gd)
	var jb := _mk_button("JUMP", Vector2(-10 + 40, 130), 34, Color(0.25, 0.45, 0.8, 0.55))
	lc.add_child(jb)
	jb.pressed.connect(func() -> void: jump_pressed.emit())
	var kb := _mk_button("KICK", Vector2(240, 150), 44, Color(0.8, 0.4, 0.1, 0.6))
	lc.add_child(kb)
	kb.pressed.connect(func() -> void: kick_pressed.emit())


func _build_misc() -> void:
	var pause := Button.new()
	pause.text = "II"
	pause.position = Vector2(1280 - 80, 10)
	pause.size = Vector2(60, 50)
	pause.pressed.connect(func() -> void: pause_pressed.emit())
	add_child(pause)


func _process(_delta: float) -> void:
	if player_fighter and is_instance_valid(player_fighter):
		_p_hp.value = player_fighter.health / max(1.0, player_fighter.max_health) * 100.0
		_p_st.value = player_fighter.stamina / max(1.0, player_fighter.max_stamina) * 100.0
	if enemy_fighter and is_instance_valid(enemy_fighter):
		_e_hp.value = enemy_fighter.health / max(1.0, enemy_fighter.max_health) * 100.0
		_e_st.value = enemy_fighter.stamina / max(1.0, enemy_fighter.max_stamina) * 100.0
	_round_lbl.text = "ROUND %d/%d" % [round_num, round_total]
	_timer_lbl.text = str(int(ceil(max(0.0, time_left))))
	if player_fighter:
		_p_dots.text = "KNOCKDOWNS %s" % _dots(player_fighter.knockdowns_suffered)
	if enemy_fighter:
		_e_dots.text = "KNOCKDOWNS %s" % _dots(enemy_fighter.knockdowns_suffered)


func _dots(n: int) -> String:
	var s := ""
	for i in range(n):
		s += "● "
	return s


func show_message(text: String) -> void:
	_msg.text = text


func set_control_side(right_handed: bool) -> void:
	# left-handed layout mirrors the clusters
	if right_handed:
		_right_cluster.position.x = 1280 - 420
		_left_cluster.position.x = 40
	else:
		_right_cluster.position.x = 40
		_left_cluster.position.x = 1280 - 420 - 260
