extends CharacterBody3D
@onready var state_machine_player: StateMachinePlayer = %StateMachinePlayer
@onready var left_foot_target: Marker3D = %LeftFootTarget
@onready var right_foot_target: Marker3D = %RightFootTarget
@export var foot_lift_speed := 10.0

@export_group("Camera")
@export_range(0.0, 1.0) var mouse_sensitivity := 0.25
@onready var camera_pivot: Node3D = %CameraPivot
var _camera_input_direction := Vector2.ZERO


var step_data: Dictionary = {
	"Idle" :				[Vector3(0.6, 0, 0), Vector3(-0.5, 0, 0)],
	"LeftFootForward" :		[Vector3(0.6, 0.6, 1.45), Vector3(-0.5, 1.1, -1.9)],
	"RightFootForward" :	[Vector3(0.6, 1.05, -1.6), Vector3(-0.5, 0.57, 1.41)]
}

func _ready() -> void:
	state_machine_player.updated.connect(_on_StateMachinePlayer_updated)
	state_machine_player.transited.connect(_on_StateMachinePlayer_transited)
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("left_foot"):
		state_machine_player.set_trigger("Left")
		var res: String = BeatManager.check_input()
		print(res)
	elif Input.is_action_just_pressed("right_foot"):
		state_machine_player.set_trigger("Right")
		var res: String = BeatManager.check_input()
		print(res)

	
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

		
func _on_StateMachinePlayer_updated(state, delta):
	#match state:
		#"Idle":
			##print("Idle..")
			#pass
		#"LeftFootForward":
			##print("LeftFootForward..")
			#pass
		#"RightFootForward":
			##print("RightFootForward..")
			#pass
	_set_foot_position(state, delta)
	pass

func _on_StateMachinePlayer_transited(from, to):
	#print("Transition(%s -> %s)" % [from, to])
	pass

func _set_foot_position(state_name, delta):
	var feet_positions: Array = step_data[state_name]
	
	#TODO
	left_foot_target.position = lerp(left_foot_target.position, feet_positions[0], foot_lift_speed * delta)
	right_foot_target.position = lerp(right_foot_target.position, feet_positions[1], foot_lift_speed * delta)
