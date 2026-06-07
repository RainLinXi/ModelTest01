class_name BeatBall extends Control

var spawn_time: float       # 生成时的时间戳
var travel_duration: float  # 从 spawn 到判定线的总时间 = beat_interval
var start_pos: Vector2      # SpawnPoint 位置
var target_pos: Vector2     # DetectionRect 位置

signal reached_detection(ball:BeatBall)   # ball 到达判定线

func setup(start, target, duration):
	start_pos = start
	target_pos = target
	travel_duration = duration
	spawn_time = Time.get_ticks_msec() / 1000.0

func _process(_delta):
	#var elapsed = Time.get_ticks_msec() / 1000.0 - spawn_time
	#var t = clamp(elapsed / travel_duration, 0.0, 1.0)
	var progress = BeatManager.beat_progress()
	position = start_pos.lerp(target_pos, progress)
	if progress >= 1.0:
		reached_detection.emit(self)
		queue_free()
		
#func get_progress() -> float:
	#var elapsed: float = Time.get_ticks_msec() / 1000.0 - spawn_time
	#return clampf(elapsed / travel_duration, 0.0, 1.0)
