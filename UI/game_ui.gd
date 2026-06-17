extends CanvasLayer


@onready var beat_label: Label = %BeatLabel
@onready var spawn_point: Marker2D = %SpawnPoint
@onready var detection_rect: ColorRect = %DetectionRect

const BEAT_BALL = preload("uid://bmsv81sdqnrdw")

var _active_balls: Array[BeatBall] = []

@export var time_interval = 0.5

func _ready() -> void:
	BeatManager.beating.connect(func(): 
		_spawn_ball()
		
		var _now := Time.get_ticks_msec() / 1000.0
		BeatManager.push_beat(_now + time_interval)
	)
	
	var now := Time.get_ticks_msec() / 1000.0

	BeatManager._history = now
	pass
	
func _spawn_ball():
	var ball: BeatBall = BEAT_BALL.instantiate()
	add_child(ball)
	ball.position = spawn_point.position
	ball.setup(spawn_point.position, detection_rect.position)
	ball.reached_detection.connect(_on_ball_reached)
	
	_active_balls.append(ball)
	pass

func _find_nearest_ball() -> BeatBall:
	# 过滤掉已销毁的
	_active_balls = _active_balls.filter(func(b): return is_instance_valid(b))

	if _active_balls.is_empty():
		return null

	# 找 progress 最接近 1.0 的（最靠近判定线的）
	var best: BeatBall = _active_balls[0]
	var best_dist: float = absf(BeatManager.beat_progress() - 1.0)
	for beat in _active_balls:
		var distance: float = absf(BeatManager.beat_progress() - 1.0)
		if distance < best_dist:
			best_dist = distance
			best = beat
	return best

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed):
		return
	if event.keycode not in [KEY_A, KEY_D]:
		return

	# 找离判定线最近的 ball
	var nearest: BeatBall = _find_nearest_ball()
	if nearest == null:
		return  # 没有 ball 在轨道上

	# 调用 beat_manager 判定
	var result: String = BeatManager.check_input()
	print("Key %s → %s (progress=%.2f)" % [
		"A" if event.keycode == KEY_A else "D",
		result,
		BeatManager.beat_progress()
	])

	beat_label.set_text(result)
	# 判定完就销毁这个 ball
	#nearest.queue_free()
	#_active_balls.erase(nearest)



func _on_ball_reached(ball: BeatBall):
	_active_balls.erase(ball)
	var result: String = BeatManager.check_input()
	print("Miss — ball passed detection rect (result=%s)" % result)
