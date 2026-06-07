extends Node

## Emitted on every beat tick. interval = time until the NEXT beat (seconds).
signal beat(next_interval: float)
## Emitted after check_input(). result = "perfect" / "good" / "miss". offset = signed seconds from nearest beat.
signal input_evaluated(result: String, offset: float)

@export var beat_interval: float = 1.0
@export var good_window: float = 0.15
@export var perfect_window: float = 0.05



func _ready() -> void:
	var timer = Timer.new()
	timer.wait_time = beat_interval
	timer.autostart = true
	timer.timeout.connect(_on_beat)
	add_child(timer)
	#timer.start()
	# fire first beat immediately
	_on_beat()


func _on_beat() -> void:
	beat.emit(beat_interval)


func check_input() -> String:
	var now: float = Time.get_ticks_msec() / 1000.0
	var nearest_beat: float = round(now / beat_interval) * beat_interval
	var offset: float = abs(now - nearest_beat)
	var signed_offset: float = now - nearest_beat

	var result: String
	if offset <= perfect_window:
		result = "perfect"
	elif offset <= good_window:
		result = "good"
	else:
		result = "miss"
	input_evaluated.emit(result, signed_offset)
	return result


func time_to_beat(n: int = 0) -> float:
	var now: float = Time.get_ticks_msec() / 1000.0
	var nearest: int = roundi(now / beat_interval)
	var target: float = (nearest + n) * beat_interval
	return target - now


## Returns progress through current beat interval, 0.0 → 1.0.
## 0.0 = beat just happened, approaching 1.0 = about to hit the next beat.
func beat_progress() -> float:
	var now: float = Time.get_ticks_msec() / 1000.0
	var prev_beat: float = floor(now / beat_interval) * beat_interval
	return (now - prev_beat) / beat_interval


## Returns true when current time falls within good_window of the nearest beat.
func is_in_good_window() -> bool:
	var remaining: float = time_to_beat()
	var elapsed: float = beat_progress() * beat_interval
	return min(remaining, elapsed) <= good_window
