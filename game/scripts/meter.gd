extends Node
## Only for testing (open the page with #clock): writes down where the time of a frame goes, every 2 seconds.
var n := 0
var t := 0.0
var step := 0.0
var draw := 0.0
var worst := 0.0
var t0 := 0

func _ready() -> void:
	process_priority = -4096
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	RenderingServer.frame_pre_draw.connect(func(): step += (Time.get_ticks_usec() - t0) / 1000.0)

func _process(dt: float) -> void:
	t0 = Time.get_ticks_usec()
	n += 1
	t += dt
	worst = maxf(worst, dt)
	var v := get_viewport().get_viewport_rid()
	draw += RenderingServer.viewport_get_measured_render_time_cpu(v) + RenderingServer.get_frame_setup_time_cpu()
	if t > 2.0:
		print("%d fps, worst %d ms, scripts %.1f ms, draw calls %.1f ms, %d draws, %dk triangles, picture %d, %s" % [n / t, worst * 1000, step / n, draw / n, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, get_parent().level, get_viewport().get_visible_rect().size * get_viewport().get_screen_transform().get_scale()])
		n = 0
		t = 0.0
		step = 0.0
		draw = 0.0
		worst = 0.0
