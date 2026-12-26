extends SceneTree
## Phase 16 baseline profiler. Renders the fight scene under a real GL context
## (xvfb + opengl3, llvmpipe) and samples engine Performance monitors after a
## warm-up window. Numbers go to stdout as one PERF line so the sandbox log can
## be grepped; nothing is written to the repo tree.
##   xvfb-run -a godot --path . --rendering-driver opengl3 \
##     -s res://16_OPTIMIZATION/profiling/profiler.gd

const WARMUP := 40
const SAMPLES := 120

func _initialize() -> void:
	await process_frame
	var fight = load("res://scenes/fight.tscn").instantiate()
	fight.player_profile = BxRoster.all()[0].duplicate()
	fight.enemy_profile = BxRoster.all()[5].duplicate()
	root.add_child(fight)
	if fight.player == null:
		fight._build()
	fight.phase = "fight"
	for i in WARMUP:
		await process_frame
	var fps := 0.0
	var dc := 0.0
	var prim := 0.0
	var objs := 0.0
	var nodes := 0.0
	for i in SAMPLES:
		await process_frame
		fps += Performance.get_monitor(Performance.TIME_FPS)
		dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		objs += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		nodes += Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var n := float(SAMPLES)
	print("PERF fps=%.1f draw_calls=%.0f primitives=%.0f objects=%.0f nodes=%.0f static_mem_mb=%.1f video_mem_mb=%.1f" % [
		fps / n, dc / n, prim / n, objs / n, nodes / n,
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
	])
	print("PERF_BUDGET target_fps=60 draw_calls<=120 primitives<=400000 nodes<=3000 video_mem_mb<=64")
	quit(0)
