extends CharacterBody3D
@onready var state_machine_player: StateMachinePlayer = %StateMachinePlayer
@onready var left_foot_target: Marker3D = %LeftFootTarget
@onready var right_foot_target: Marker3D = %RightFootTarget
@export var foot_lift_speed := 10.0
@onready var physical_bone_simulator_3d: PhysicalBoneSimulator3D = %PhysicalBoneSimulator3D

@export_group("Camera")
@export_range(0.0, 1.0) var mouse_sensitivity := 0.25
@onready var camera_pivot: Node3D = %CameraPivot
var _camera_input_direction := Vector2.ZERO

@export_group("Player")
@export var acceleration: float = 2.0
var cur_velocity: float = 0.0
var velocity_pre: float = 0.0
var cur_time: float = 0.0
var time_pre: float = 0.0
var delta_time: float = 0.0
var delta_time_pre: float = 0.0

var _is_ragdoll_full = false

var step_data: Dictionary = {
	"Idle" :				[Vector3(0.6, 0, 0), Vector3(-0.5, 0, 0)],
	"LeftFootForward" :		[Vector3(0.6, 0.6, 1.45), Vector3(-0.5, 1.1, -1.9)],
	"RightFootForward" :	[Vector3(0.6, 1.05, -1.6), Vector3(-0.5, 0.57, 1.41)]
}

func _ready() -> void:
	state_machine_player.updated.connect(_on_StateMachinePlayer_updated)
	state_machine_player.transited.connect(_on_StateMachinePlayer_transited)
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	BeatController.checked.connect(_on_beat_checked)
	BeatController.failed.connect(_on_beat_failed)
	
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("left_foot"):
		state_machine_player.set_trigger("Left")
		#var res: String = BeatManager.check_input()
		#print(res)
	elif Input.is_action_just_pressed("right_foot"):
		state_machine_player.set_trigger("Right")
		#var res: String = BeatManager.check_input()
		#print(res)

	if Input.is_action_just_pressed("stand"):
		state_machine_player.set_trigger("Stand")
	
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			_camera_input_direction = (event as InputEventMouseMotion).screen_relative * mouse_sensitivity


func _process(delta: float) -> void:
	camera_pivot.rotation.x += _camera_input_direction.y * delta
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -PI / 6.0, PI / 3.0)
	camera_pivot.rotation.y -= _camera_input_direction.x * delta
	_camera_input_direction = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if cur_velocity > 0:
		velocity.z = -cur_velocity
	else:
		velocity.z = move_toward(velocity.z, 0, 1.0)
	move_and_slide()

func _on_StateMachinePlayer_updated(state, delta):
	match state:
		"Idle":
			#print("Idle..")
			_toggle_ragdoll(false)
			_set_foot_position(state, delta)
			pass
		"LeftFootForward":
			#print("LeftFootForward..")
			_set_foot_position(state, delta)
			pass
		"RightFootForward":
			#print("RightFootForward..")
			_set_foot_position(state, delta)
			pass
		"Fall":
			_toggle_ragdoll(true)
			pass
	pass

func _on_StateMachinePlayer_transited(from, to):
	print("Transition(%s -> %s)" % [from, to])
	pass

func _set_foot_position(state_name, delta):
	var feet_positions: Array = step_data[state_name]
	
	#TODO
	left_foot_target.position = lerp(left_foot_target.position, feet_positions[0], foot_lift_speed * delta)
	right_foot_target.position = lerp(right_foot_target.position, feet_positions[1], foot_lift_speed * delta)


func _on_beat_checked(cnt: int):
	
	#脚移动的动画
	var state: String = state_machine_player.get_current()
	print(state)
	if state == "LeftFootForward":
		state_machine_player.set_trigger("Right")
	elif state == "RightFootForward" or state == "Idle":
		state_machine_player.set_trigger("Left")
		
	#移动
	var beat := BeatController.sampler(cnt)
	delta_time = beat - time_pre
	if is_equal_approx(delta_time, delta_time_pre):
		#当前加速度为零
		cur_velocity = velocity_pre
	else:
		#存在加速度，使用恒定加速度计算
		cur_velocity = velocity_pre + acceleration * delta_time
	
	delta_time_pre = delta_time
	velocity_pre = cur_velocity
	time_pre = beat
	
	
	pass

func _on_beat_failed():
	
	cur_velocity = 0.0
	velocity_pre = 0.0
	cur_time = 0.0
	time_pre = 0.0
	delta_time = 0.0
	delta_time_pre = 0.0
	
	#摔倒
	state_machine_player.set_trigger("Fall")
	
	pass

func _toggle_ragdoll(value: bool) -> void:
	if value:
		physical_bone_simulator_3d.physical_bones_start_simulation()
		_is_ragdoll_full = true
	else:
		physical_bone_simulator_3d.physical_bones_stop_simulation()
		_is_ragdoll_full = false
