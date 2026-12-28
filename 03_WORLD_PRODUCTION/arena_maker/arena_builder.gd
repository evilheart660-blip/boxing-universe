class_name BxArena
extends Node3D
## Builds a modular boxing arena: ring, ropes, corner posts, apron, ring of
## lights, crowd stands and a camera-friendly entrance. Reusable for all venues.

@export var style: String = "championship"   ## championship | stadium | club | underground | gym | outdoor | tournament
@export var crowd_density: int = 2           ## 0 low .. 3 ultra

const RING_HALF := 3.2          ## ring centre to corner post (m)
const RING_FLOOR_Y := 0.9
const ROPE_H := 1.45
const CROWD_GLB := "res://02_ASSET_PRODUCTION/assets/crowd.glb"

var _t: float = 0.0
var _crowd_root: Node3D
var _spotlights: Array = []
var _crowd: Array = []
var _built: bool = false


func _ready() -> void:
	build()


func build() -> void:
	if _built:
		return
	_built = true
	for c in get_children():
		c.queue_free()
	_crowd.clear()
	_spotlights.clear()
	var pal := _palette()
	_build_floor(pal)
	_build_ring(pal)
	_build_corner_posts(pal)
	_build_ropes(pal)
	_build_lighting(pal)
	_build_crowd(pal)
	_build_backdrop(pal)
	_batch_static()


func _palette() -> Dictionary:
	match style:
		"stadium":
			return {"floor": Color(0.05, 0.14, 0.1), "canvas": Color(0.86, 0.88, 0.92), "rope": Color(0.1, 0.45, 0.9), "post": Color(0.85, 0.86, 0.9), "apron": Color(0.06, 0.1, 0.22), "light": Color(0.75, 0.86, 1.0), "crowd": [Color(0.1, 0.3, 0.6), Color(0.75, 0.12, 0.12), Color(0.85, 0.8, 0.2), Color(0.2, 0.55, 0.25), Color(0.6, 0.6, 0.65)]}
		"club":
			return {"floor": Color(0.16, 0.13, 0.1), "canvas": Color(0.72, 0.74, 0.76), "rope": Color(0.75, 0.12, 0.1), "post": Color(0.3, 0.28, 0.26), "apron": Color(0.14, 0.1, 0.08), "light": Color(1.0, 0.86, 0.68), "crowd": [Color(0.25, 0.2, 0.18), Color(0.4, 0.25, 0.15), Color(0.15, 0.15, 0.18), Color(0.5, 0.4, 0.3)]}
		"underground":
			return {"floor": Color(0.07, 0.07, 0.08), "canvas": Color(0.42, 0.42, 0.45), "rope": Color(0.8, 0.55, 0.1), "post": Color(0.2, 0.2, 0.22), "apron": Color(0.05, 0.05, 0.06), "light": Color(1.0, 0.72, 0.38), "crowd": [Color(0.12, 0.12, 0.14), Color(0.3, 0.22, 0.12), Color(0.2, 0.2, 0.22), Color(0.4, 0.2, 0.1)]}
		"gym":
			return {"floor": Color(0.38, 0.32, 0.24), "canvas": Color(0.66, 0.68, 0.7), "rope": Color(0.85, 0.2, 0.15), "post": Color(0.45, 0.45, 0.48), "apron": Color(0.3, 0.24, 0.18), "light": Color(0.98, 0.92, 0.82), "crowd": [Color(0.3, 0.3, 0.32), Color(0.5, 0.35, 0.2)]}
		"outdoor":
			return {"floor": Color(0.12, 0.2, 0.1), "canvas": Color(0.8, 0.82, 0.85), "rope": Color(0.9, 0.2, 0.15), "post": Color(0.5, 0.5, 0.55), "apron": Color(0.08, 0.14, 0.2), "light": Color(1.0, 0.9, 0.75), "crowd": [Color(0.25, 0.35, 0.2), Color(0.65, 0.2, 0.2), Color(0.8, 0.75, 0.3), Color(0.3, 0.45, 0.7)]}
		"tournament":
			return {"floor": Color(0.1, 0.08, 0.16), "canvas": Color(0.84, 0.82, 0.86), "rope": Color(0.55, 0.3, 0.85), "post": Color(0.8, 0.8, 0.86), "apron": Color(0.14, 0.08, 0.26), "light": Color(0.86, 0.8, 1.0), "crowd": [Color(0.4, 0.2, 0.6), Color(0.2, 0.4, 0.6), Color(0.75, 0.6, 0.2), Color(0.5, 0.5, 0.55)]}
		_:
			return {"floor": Color(0.05, 0.05, 0.07), "canvas": Color(0.88, 0.88, 0.9), "rope": Color(0.82, 0.1, 0.1), "post": Color(0.85, 0.86, 0.9), "apron": Color(0.08, 0.08, 0.14), "light": Color(1.0, 0.95, 0.86), "crowd": [Color(0.15, 0.15, 0.2), Color(0.6, 0.15, 0.15), Color(0.7, 0.65, 0.2), Color(0.2, 0.3, 0.5), Color(0.35, 0.35, 0.4)]}


## Shared-resource caches (Phase 16): every arena used to allocate a fresh
## StandardMaterial3D and a fresh BoxMesh per box. 300+ unique materials killed
## batching (profile: 314 draw calls vs budget 120). Keyed caches make repeated
## boxes share one mesh+material so the renderer can batch/instance them.
var _mat_cache: Dictionary = {}
var _box_cache: Dictionary = {}
var _cyl_cache: Dictionary = {}


func _mat(c: Color, rough: float = 0.7, metal: float = 0.0) -> StandardMaterial3D:
	var key := "%.3f_%.3f_%.3f_%.2f_%.2f" % [c.r, c.g, c.b, rough, metal]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	_mat_cache[key] = m
	return m


func _box(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var key := "%.2f_%.2f_%.2f" % [size.x, size.y, size.z]
	if not _box_cache.has(key):
		var bm := BoxMesh.new()
		bm.size = size
		_box_cache[key] = bm
	mi.mesh = _box_cache[key]
	mi.position = pos
	mi.material_override = m
	parent.add_child(mi)
	return mi


func _cyl(parent: Node3D, radius: float, height: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var key := "%.2f_%.2f" % [radius, height]
	if not _cyl_cache.has(key):
		var cm := CylinderMesh.new()
		cm.top_radius = radius
		cm.bottom_radius = radius
		cm.height = height
		cm.radial_segments = 12
		_cyl_cache[key] = cm
	mi.mesh = _cyl_cache[key]
	mi.position = pos
	mi.material_override = m
	parent.add_child(mi)
	return mi


## Tube following a polyline (rope with sag, truss chords). Built with
## SurfaceTool so a whole rope is one draw call instead of box segments.
func _tube(points: Array, radius: float, sides: int = 6) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for i in points.size():
		var p: Vector3 = points[i]
		var dir: Vector3
		if i == 0:
			dir = (points[1] - p)
		elif i == points.size() - 1:
			dir = (p - points[i - 1])
		else:
			dir = (points[i + 1] - points[i - 1])
		dir = dir.normalized()
		var right: Vector3 = dir.cross(Vector3.UP)
		if right.length() < 0.01:
			right = Vector3.RIGHT
		right = right.normalized()
		var up: Vector3 = right.cross(dir).normalized()
		var ring: Array = []
		for s in sides:
			var a := TAU * float(s) / float(sides)
			ring.append(p + right * cos(a) * radius + up * sin(a) * radius)
		rings.append(ring)
	for i in rings.size() - 1:
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for s in sides:
			var s2: int = (s + 1) % sides
			var a: Vector3 = r0[s]
			var b: Vector3 = r0[s2]
			var c: Vector3 = r1[s]
			var d: Vector3 = r1[s2]
			st.add_vertex(a); st.add_vertex(c); st.add_vertex(b)
			st.add_vertex(b); st.add_vertex(c); st.add_vertex(d)
	st.generate_normals()
	return st.commit()


func _add_tube(parent: Node3D, points: Array, radius: float, m: Material, sides: int = 6) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _tube(points, radius, sides)
	mi.material_override = m
	parent.add_child(mi)
	return mi


func _build_floor(pal: Dictionary) -> void:
	var ground := _box(self, Vector3(46, 0.2, 46), Vector3(0, -0.1, 0), _mat(pal["floor"], 0.9))
	ground.name = "Floor"


func _build_ring(pal: Dictionary) -> void:
	var canvas := _box(self, Vector3(RING_HALF * 2, 0.12, RING_HALF * 2), Vector3(0, RING_FLOOR_Y - 0.06, 0), _mat(pal["canvas"], 0.75))
	canvas.name = "Canvas"
	# apron
	_box(self, Vector3(RING_HALF * 2 + 1.6, 0.5, RING_HALF * 2 + 1.6), Vector3(0, RING_FLOOR_Y - 0.37, 0), _mat(pal["apron"], 0.8))
	# centre logo ring
	var logo := MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 0.9; cm.bottom_radius = 0.9; cm.height = 0.01; cm.radial_segments = 32
	logo.mesh = cm
	logo.position = Vector3(0, RING_FLOOR_Y + 0.005, 0)
	logo.material_override = _mat(pal["rope"], 0.6)
	add_child(logo)
	var logo2 := MeshInstance3D.new()
	var cm2 := CylinderMesh.new(); cm2.top_radius = 0.6; cm2.bottom_radius = 0.6; cm2.height = 0.012; cm2.radial_segments = 32
	logo2.mesh = cm2
	logo2.position = Vector3(0, RING_FLOOR_Y + 0.006, 0)
	logo2.material_override = _mat(pal["canvas"], 0.6)
	add_child(logo2)


func _build_corner_posts(pal: Dictionary) -> void:
	var mat := _mat(pal["post"], 0.4, 0.6)
	var corners := [Vector3(-RING_HALF, 0, -RING_HALF), Vector3(RING_HALF, 0, -RING_HALF), Vector3(-RING_HALF, 0, RING_HALF), Vector3(RING_HALF, 0, RING_HALF)]
	for c in corners:
		_cyl(self, 0.09, ROPE_H + 0.15, Vector3(c.x, RING_FLOOR_Y + (ROPE_H + 0.15) * 0.5, c.z), mat)
		# corner pad
		_box(self, Vector3(0.22, 0.5, 0.22), Vector3(c.x, RING_FLOOR_Y + ROPE_H - 0.25, c.z), _mat(pal["rope"], 0.5))
	# turnbuckle caps
	for c in corners:
		_cyl(self, 0.11, 0.06, Vector3(c.x, RING_FLOOR_Y + ROPE_H + 0.18, c.z), _mat(Color(0.9, 0.8, 0.2), 0.3, 0.8))


func _build_ropes(pal: Dictionary) -> void:
	var mat := _mat(pal["rope"], 0.65)
	# sagging rope tubes between corners, 3 levels x 4 sides
	var corners := [Vector3(-RING_HALF, 0, -RING_HALF), Vector3(RING_HALF, 0, -RING_HALF), Vector3(RING_HALF, 0, RING_HALF), Vector3(-RING_HALF, 0, RING_HALF)]
	for i in range(3):
		var y := RING_FLOOR_Y + 0.45 + i * 0.42
		for c in range(4):
			var a: Vector3 = corners[c]
			var b: Vector3 = corners[(c + 1) % 4]
			var pts: Array = []
			for k in range(9):
				var f := float(k) / 8.0
				var p: Vector3 = a.lerp(b, f)
				p.y = y - sin(f * PI) * 0.05
				pts.append(p)
			_add_tube(self, pts, 0.022, mat, 8)


func _build_lighting(pal: Dictionary) -> void:
	# overhead ring of truss lights
	var light_mat := _mat(Color(0.9, 0.9, 0.95), 0.35, 0.7)
	var glow_mat := _mat(pal["light"], 0.2).duplicate() as StandardMaterial3D
	glow_mat.emission_enabled = true
	glow_mat.emission = pal["light"]
	glow_mat.emission_energy_multiplier = 2.4
	for i in range(8):
		var a := TAU * float(i) / 8.0
		var p := Vector3(cos(a) * 5.2, 7.5, sin(a) * 5.2)
		_box(self, Vector3(0.55, 0.22, 0.55), p, light_mat)
		_box(self, Vector3(0.34, 0.05, 0.34), p + Vector3(0, -0.14, 0), glow_mat)
	# 4 key lights + fill
	for i in range(4):
		var a := TAU * float(i) / 4.0 + PI * 0.25
		var l := SpotLight3D.new()
		l.position = Vector3(cos(a) * 5.0, 7.2, sin(a) * 5.0)
		l.look_at_from_position(l.position, Vector3(0, RING_FLOOR_Y, 0), Vector3.UP)
		l.light_color = pal["light"]
		l.light_energy = 4.5
		l.spot_range = 18.0
		l.spot_angle = 42.0
		l.spot_attenuation = 0.9
		l.shadow_enabled = false      # mobile: no real-time shadows, baked ambient only
		add_child(l)
		_spotlights.append(l)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 4.2, 0)
	fill.light_color = Color(pal["light"]).lerp(Color.WHITE, 0.4)
	fill.light_energy = 1.2
	fill.omni_range = 14.0
	fill.shadow_enabled = false
	add_child(fill)
	# crowd rim lights
	var rim := OmniLight3D.new()
	rim.position = Vector3(0, 3.0, -8.0)
	rim.light_color = pal["light"]
	rim.light_energy = 1.4
	rim.omni_range = 18.0
	add_child(rim)


func _build_crowd(pal: Dictionary) -> void:
	_crowd_root = Node3D.new()
	_crowd_root.name = "Crowd"
	add_child(_crowd_root)
	var count := 60 + crowd_density * 60
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var cols: Array = pal["crowd"]
	# Real seated spectators from 02_ASSET_PRODUCTION/assets/crowd.glb, drawn as
	# one MultiMesh (single draw call) with per-instance tint.
	var ps: PackedScene = load(CROWD_GLB) if ResourceLoader.exists(CROWD_GLB) else null
	var mmi: MultiMeshInstance3D = null
	if ps != null:
		var inst: Node = ps.instantiate()
		var mi := _first_mesh(inst)
		if mi != null and mi.mesh != null:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = mi.mesh
			mm.instance_count = count
			mmi = MultiMeshInstance3D.new()
			mmi.name = "Spectators"
			mmi.multimesh = mm
			mmi.material_override = _crowd_mat()
			_crowd_root.add_child(mmi)
		inst.free()
	var idx := 0
	for i in range(count):
		var row := 0
		if i > count * 0.66:
			row = 2
		elif i > count * 0.33:
			row = 1
		var a := rng.randf() * TAU
		var r := 9.0 + row * 1.6 + rng.randf() * 0.9
		var pos := Vector3(cos(a) * r, 0.4 + row * 0.5, sin(a) * r)
		if pos.z < -4.5 and abs(pos.x) < 5.5:
			pos.z -= 3.0
		var col: Color = cols[rng.randi() % cols.size()]
		var s := rng.randf_range(0.94, 1.08)
		if mmi != null:
			var b := Basis(Vector3.UP, -a + PI * 0.5).scaled(Vector3(s, s, s))
			mmi.multimesh.set_instance_transform(idx, Transform3D(b, pos))
			mmi.multimesh.set_instance_color(idx, col)
			idx += 1
		else:
			# fallback when the GLB is missing: simple capsule-ish figure
			var person := _box(_crowd_root, Vector3(0.42, rng.randf_range(0.7, 1.0), 0.34), pos, _mat(col, 0.85))
			person.rotation.y = -a
			_crowd.append(person)
	if mmi != null:
		mmi.multimesh.instance_count = idx
	# crowd stands tiers
	for i in range(3):
		var tier := _box(self, Vector3(30, 0.45, 1.4), Vector3(0, 0.15 + i * 0.5, -11.0 - i * 1.5), _mat(Color(pal["floor"]).lightened(0.15), 0.9))
		tier.name = "Stand%d" % i
		_box(self, Vector3(30, 0.45, 1.4), Vector3(0, 0.15 + i * 0.5, 11.0 + i * 1.5), _mat(Color(pal["floor"]).lightened(0.15), 0.9))


func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := _first_mesh(c)
		if r != null:
			return r
	return null


func _crowd_mat() -> StandardMaterial3D:
	# vertex colours * instance colours, matte fabric look
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _build_backdrop(pal: Dictionary) -> void:
	# truss arches + entrance tunnel
	var truss := _mat(Color(0.2, 0.2, 0.24), 0.5, 0.5)
	for sx in [-9.0, 9.0]:
		_cyl(self, 0.14, 8.0, Vector3(sx, 4.0, -12.0), truss)
	_box(self, Vector3(18.4, 0.3, 0.3), Vector3(0, 8.0, -12.0), truss)
	# big screen (emissive panel) above the entrance
	var screen_mat := _mat(Color(0.05, 0.07, 0.12), 0.2).duplicate() as StandardMaterial3D
	screen_mat.emission_enabled = true
	screen_mat.emission = pal["rope"]
	screen_mat.emission_energy_multiplier = 0.8
	_box(self, Vector3(6.0, 2.6, 0.2), Vector3(0, 5.6, -12.2), screen_mat)
	# ambient world
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.02, 0.025, 0.04)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.38, 0.5)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.glow_enabled = true
	e.glow_intensity = 0.5
	e.glow_bloom = 0.25
	e.fog_enabled = true
	e.fog_light_color = Color(0.06, 0.07, 0.12)
	e.fog_density = 0.004
	env.environment = e
	add_child(env)


## Static batching (Phase 16): merge every direct arena mesh that shares a
## material into ONE MeshInstance3D per material. Before this, each box / post /
## rope / light fixture was its own MeshInstance3D with its own surface: 55
## arena meshes (profile draw_calls=314 vs budget 120). Crowd (MultiMesh) and
## the named Floor / Canvas nodes (looked up by name in tests) stay separate.
func _batch_static() -> void:
	var groups: Dictionary = {}
	for c in get_children():
		if not (c is MeshInstance3D) or c is MultiMeshInstance3D:
			continue
		var mi := c as MeshInstance3D
		if mi.mesh == null or mi.material_override == null:
			continue
		if mi.name == "Floor" or mi.name == "Canvas":
			continue
		var key := mi.material_override.get_instance_id()
		if not groups.has(key):
			groups[key] = []
		groups[key].append(mi)
	var n := 0
	for key in groups:
		var list: Array = groups[key]
		if list.size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for mi in list:
			var xf: Transform3D = mi.transform
			for surf in mi.mesh.get_surface_count():
				st.append_from(mi.mesh, surf, xf)
		var merged := MeshInstance3D.new()
		merged.name = "Batch%d" % n
		merged.mesh = st.commit()
		merged.material_override = list[0].material_override
		# merged props are flat geometry; casting them into both shadow maps
		# doubled their draw-call cost for no visible gain.
		merged.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(merged)
		for mi in list:
			remove_child(mi)
			mi.queue_free()
		n += 1


func _process(delta: float) -> void:
	_t += delta
	# subtle crowd bob + light shimmer
	for i in range(min(_crowd.size(), 40)):
		var c: MeshInstance3D = _crowd[i]
		c.position.y += sin(_t * 2.2 + float(i) * 0.7) * 0.0015
	for i in range(_spotlights.size()):
		var l: SpotLight3D = _spotlights[i]
		l.light_energy = 4.5 + sin(_t * 0.8 + float(i) * 1.3) * 0.25
