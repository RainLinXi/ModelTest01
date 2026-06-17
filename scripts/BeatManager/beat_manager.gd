class_name HeartBeat extends Node

signal beating(t: int)

var _last_time : int = 0 # msec - 上一次process的时间
var _delta_time : int = 0 # msec - 距离上一次process的时间差
var _base_time : int = 0 # msec - 节拍序列的启动时间

var _sampler : Callable
var _t : int = 0
var _is_active : bool = false

func _physics_process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	_delta_time = now - _last_time
	_last_time = now
	
	if not _is_active:
		return
	
	var beat : float = _sampler.call(_t)
	if is_nan(beat) or now < (_base_time + beat * 1000):
		return
	_t += 1
	beating.emit(_t - 1)

func bind_sampler(sampler: Callable) -> void:
	_sampler = sampler
	_t = 1
	_is_active = false
	_base_time = 0

func launch() -> void:
	assert(_sampler != null, "尚未指定采样器.")
	_t = 1
	_is_active = true
	_base_time = Time.get_ticks_msec()

func launch_sampler(sampler: Callable) -> void:
	_sampler = sampler
	_t = 1
	_is_active = true
	_base_time = Time.get_ticks_msec()

func time_to_beat(t: int = 0) -> float:
	var now := Time.get_ticks_msec()
	if t == -1:
		var beat : float = _sampler.call(_t - 1)
		return (now - (_base_time + beat * 1000)) / 1000
	else:
		var beat : float = _sampler.call(_t + t)
		return ((_base_time + beat * 1000) - now) / 1000

func beat_progress() -> float:
	var now := Time.get_ticks_msec()
	var prev : int = now - (_base_time + _sampler.call(_t - 1) * 1000)
	var next : int = (_base_time + _sampler.call(_t) * 1000) - now
	return clamp((now - prev)/(next - now), 0.0, 1.0)
