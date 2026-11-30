class_name PerfLog
extends Node
## SIRF DEBUG BUILD: har 2 second mein FPS / draw calls / triangles / memory logcat mein likhta hai.
## Phone par lag naapne ke liye: adb logcat -s godot | grep PERF
## Release build mein main.gd ise jodta hi nahi.

var _t := 0.0
var _min_fps := 999.0
var _frames := 0
var _slow := 0      # 50 ms se lambe frames (atkan)


func _process(delta: float) -> void:
	_t += delta
	_frames += 1
	if delta > 0.05:
		_slow += 1
	_min_fps = minf(_min_fps, 1.0 / maxf(delta, 0.0001))
	if _t < 2.0:
		return
	print("[PERF] fps=%d min=%d slow=%d/%d draws=%d objs=%d tris=%dk mem=%.0fMB vram=%.0fMB nodes=%d" % [
		int(_frames / _t), int(_min_fps), _slow, _frames,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
	])
	_t = 0.0
	_frames = 0
	_slow = 0
	_min_fps = 999.0
