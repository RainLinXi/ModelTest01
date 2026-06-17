extends Node

signal begin()
signal checked(cnt: int)
signal failed()

@export var good_window: float = 0.1

var beats: Array[float] = [1.0, 2.0, 2.9, 3.7, 4.4, 5.0]

var beat_counter : int = 1
var is_accelerating: bool = false

func _ready() -> void:
	BeatManager.beating.connect(_on_beating)
	pass
func _process(delta: float) -> void:
	# 接受输入
	if Input.is_action_just_pressed("left_click"):
		if not is_accelerating: # 开始 beat 序列
			BeatManager.launch_sampler(sampler)
			is_accelerating = true
			begin.emit()
		else: # 正在进行 beat 序列
			if check_input():
				beat_counter += 1
				checked.emit(beat_counter - 1)
			else:
				reset()
				failed.emit()

func reset():
	BeatManager.bind_sampler(func(): pass)
	beat_counter = 1
	is_accelerating = false

func _on_beating(t: int) -> void:
	var task := func():
		if beat_counter <= t:
			reset()
			failed.emit()
	get_tree().create_timer(good_window).timeout.connect(task, CONNECT_ONE_SHOT)

func check_input() -> bool:
	var next_t : float = abs(BeatManager.time_to_beat(0))
	var prev_t : float = abs(BeatManager.time_to_beat(-1))
	if next_t <= good_window or prev_t <= good_window:
		return true
	else:
		return false

func sampler(index: int) -> float:
	if index == 0:
		return 0
	if index <= 6:
		return beats[index - 1]
	else:
		return (index - 6) * 0.5 + 5.0
