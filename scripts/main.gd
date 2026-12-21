extends Node
## Main menu + scene routing. Builds the menu in code so there is no binary
## scene to keep in sync.

const FIGHT_SCENE := "res://scenes/fight.tscn"

var _ui: CanvasLayer
var _menu: Control
var _fight: BxFight
var _mode: String = "menu"
var _diff: String = "normal"
var _arena: String = "championship"
var _selected: int = 0
var _career: Dictionary = {}


func _ready() -> void:
	_load_save()
	_build_ui()
	_show_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _mode == "menu":
		get_tree().quit()


# ---------------------------------------------------------------- save

const SAVE_PATH := "user://career.json"
const SAVE_BAK := "user://career.json.bak"


func _load_save() -> void:
	_career = {"career": {}, "settings": {"difficulty": "normal", "arena": "championship", "music": 0.8, "sfx": 1.0, "crowd": 0.8, "left_handed": false}, "coins": 0}
	var path := SAVE_PATH
	if not FileAccess.file_exists(path) and FileAccess.file_exists(SAVE_BAK):
		path = SAVE_BAK
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f:
			var raw := f.get_as_text()
			var parsed = JSON.parse_string(raw)
			if parsed is Dictionary:
				for k in parsed.keys():
					_career[k] = parsed[k]
	_diff = str(_career.get("settings", {}).get("difficulty", "normal"))
	_arena = str(_career.get("settings", {}).get("arena", "championship"))


func _save() -> void:
	var tmp := SAVE_PATH + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_career, "  "))
	f.close()
	# keep the previous save as a backup, then swap the new one in
	if FileAccess.file_exists(SAVE_PATH):
		var prev := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if prev:
			var old_text := prev.get_as_text()
			prev.close()
			var b := FileAccess.open(SAVE_BAK, FileAccess.WRITE)
			if b:
				b.store_string(old_text)
				b.close()
	var d := DirAccess.open("user://")
	if d:
		d.rename(tmp, SAVE_PATH)


# ---------------------------------------------------------------- ui

func _mk_btn(text: String, pos: Vector2, size: Vector2, cb: Callable, fsize: int = 26) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.add_theme_font_size_override("font_size", fsize)
	b.pressed.connect(cb)
	return b


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 5
	add_child(_ui)
	_menu = Control.new()
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.size = Vector2(1280, 720)
	_ui.add_child(_menu)

	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.04, 0.055)
	bg.size = Vector2(1280, 720)
	_menu.add_child(bg)

	var title := Label.new()
	title.text = "AAA BOXING UNIVERSE"
	title.position = Vector2(0, 60)
	title.size = Vector2(1280, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 62)
	title.add_theme_color_override("font_color", Color(1, 0.86, 0.35))
	_menu.add_child(title)

	var sub := Label.new()
	sub.text = "GODOT 4.4.1  ·  ANDROID  ·  OFFLINE PLAYABLE"
	sub.position = Vector2(0, 140)
	sub.size = Vector2(1280, 30)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	_menu.add_child(sub)

	var y := 210
	var bw := Vector2(360, 62)
	var bx := 460.0
	_menu.add_child(_mk_btn("QUICK FIGHT", Vector2(bx, y), bw, func() -> void: _start_fight("quick"))); y += 74
	_menu.add_child(_mk_btn("CAREER", Vector2(bx, y), bw, func() -> void: _start_fight("career"))); y += 74
	_menu.add_child(_mk_btn("TOURNAMENT", Vector2(bx, y), bw, func() -> void: _start_fight("tournament"))); y += 74
	_menu.add_child(_mk_btn("TRAINING", Vector2(bx, y), bw, func() -> void: _start_fight("training"))); y += 74
	_menu.add_child(_mk_btn("SETTINGS", Vector2(bx, y), bw, func() -> void: _show_settings())); y += 74
	_menu.add_child(_mk_btn("EXIT", Vector2(bx, y), bw, func() -> void: get_tree().quit()))

	var foot := Label.new()
	foot.text = "Fictional fighters. No real boxers. Free build, no ads, no pay-to-win."
	foot.position = Vector2(0, 690)
	foot.size = Vector2(1280, 26)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_size_override("font_size", 14)
	foot.add_theme_color_override("font_color", Color(0.45, 0.5, 0.6))
	_menu.add_child(foot)


func _show_menu() -> void:
	_mode = "menu"
	if _fight:
		_fight.queue_free()
		_fight = null
	get_tree().paused = false
	_menu.visible = true


func _clear_menu() -> void:
	for c in _menu.get_children():
		if c.has_meta("sub"):
			c.queue_free()


func _show_settings() -> void:
	_clear_menu()
	var panel := Panel.new()
	panel.set_meta("sub", true)
	panel.position = Vector2(340, 150)
	panel.size = Vector2(600, 430)
	_menu.add_child(panel)
	var t := Label.new()
	t.text = "SETTINGS"
	t.position = Vector2(0, 16)
	t.size = Vector2(600, 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 32)
	panel.add_child(t)

	var d_idx := 0
	var diffs := ["easy", "normal", "hard", "expert"]
	d_idx = diffs.find(_diff)
	var dbtn := _mk_btn("DIFFICULTY: " + _diff.to_upper(), Vector2(120, 80), Vector2(360, 56), Callable())
	panel.add_child(dbtn)
	dbtn.pressed.connect(func() -> void:
		d_idx = (d_idx + 1) % diffs.size()
		_diff = diffs[d_idx]
		dbtn.text = "DIFFICULTY: " + _diff.to_upper()
		_career["settings"]["difficulty"] = _diff)

	var arenas := ["championship", "stadium", "club", "underground", "gym", "outdoor", "tournament"]
	var a_idx: int = max(0, arenas.find(_arena))
	var abtn := _mk_btn("ARENA: " + _arena.to_upper(), Vector2(120, 150), Vector2(360, 56), Callable())
	panel.add_child(abtn)
	abtn.pressed.connect(func() -> void:
		a_idx = (a_idx + 1) % arenas.size()
		_arena = arenas[a_idx]
		abtn.text = "ARENA: " + _arena.to_upper()
		_career["settings"]["arena"] = _arena)

	var lh := CheckButton.new()
	lh.text = "Left-handed layout"
	lh.position = Vector2(120, 225)
	lh.size = Vector2(360, 50)
	lh.button_pressed = bool(_career["settings"].get("left_handed", false))
	lh.toggled.connect(func(on: bool) -> void: _career["settings"]["left_handed"] = on)
	panel.add_child(lh)

	var close := _mk_btn("BACK", Vector2(220, 340), Vector2(160, 56), Callable())
	panel.add_child(close)
	close.pressed.connect(func() -> void:
		_save()
		_clear_menu())


# ---------------------------------------------------------------- fight

func _start_fight(mode: String) -> void:
	_clear_menu()
	_menu.visible = false
	_mode = mode
	var roster := BxRoster.all()
	_selected = (_selected + 1) % roster.size()
	var player_prof: Dictionary = roster[0].duplicate()
	player_prof["name"] = "YOU"
	var enemy_prof: Dictionary = roster[_selected].duplicate()
	if mode == "career":
		var c: Dictionary = _career.get("career", {})
		if not c.has("wins"):
			c["wins"] = 0
			c["losses"] = 0
			c["ko"] = 0
			c["fights"] = 0
		_career["career"] = c
		enemy_prof = roster[clamp(int(c["fights"]) + 3, 0, roster.size() - 1)].duplicate()

	_fight = BxFight.new()
	_fight.player_profile = player_prof
	_fight.enemy_profile = enemy_prof
	_fight.difficulty = _diff
	_fight.arena_style = _arena
	_fight.rounds_total = 3 if mode != "training" else 1
	_fight.fight_finished.connect(_on_fight_finished)
	add_child(_fight)
	_fight.hud.set_control_side(not bool(_career["settings"].get("left_handed", false)))


func _on_fight_finished(result: Dictionary) -> void:
	var winner := str(result.get("winner", "none"))
	if _mode == "career" and winner != "none":
		var c: Dictionary = _career.get("career", {})
		c["fights"] = int(c.get("fights", 0)) + 1
		if winner == "player":
			c["wins"] = int(c.get("wins", 0)) + 1
			if str(result.get("method", "")) == "TKO":
				c["ko"] = int(c.get("ko", 0)) + 1
			_career["coins"] = int(_career.get("coins", 0)) + 150
		else:
			c["losses"] = int(c.get("losses", 0)) + 1
			_career["coins"] = int(_career.get("coins", 0)) + 40
		_career["career"] = c
		_save()
	_show_menu()
	_show_result(result)


func _show_result(result: Dictionary) -> void:
	_clear_menu()
	var panel := Panel.new()
	panel.set_meta("sub", true)
	panel.position = Vector2(340, 200)
	panel.size = Vector2(600, 300)
	_menu.add_child(panel)
	var w := str(result.get("winner", "none"))
	var l := Label.new()
	l.text = "YOU WIN!" if w == "player" else ("DRAW" if w == "draw" else "YOU LOSE")
	l.position = Vector2(0, 40)
	l.size = Vector2(600, 60)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 48)
	panel.add_child(l)
	var l2 := Label.new()
	l2.text = "%s  ·  round %d" % [str(result.get("method", "")), int(result.get("rounds", 1))]
	l2.position = Vector2(0, 110)
	l2.size = Vector2(600, 30)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l2.add_theme_font_size_override("font_size", 20)
	panel.add_child(l2)
	var back := _mk_btn("CONTINUE", Vector2(200, 190), Vector2(200, 60), func() -> void:
		_clear_menu())
	panel.add_child(back)
