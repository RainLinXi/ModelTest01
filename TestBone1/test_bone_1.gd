extends CharacterBody3D

@onready var skeleton_3d: Skeleton3D = $Skeleton3D
@onready var physical_bone_simulator_3d: PhysicalBoneSimulator3D = $Skeleton3D/PhysicalBoneSimulator3D
@onready var camera_pivot: Node3D = %CameraPivot
@onready var camera_3d: Camera3D = %Camera3D

const SPEED = 8.0
@export_group("Movement")
@export var move_speed := 8.0
@export var acceleration := 20.0
@export var rotation_speed := 12.0
@export var gravity := -30.0

@export_group("Camera")
@export_range(0.0, 1.0) var mouse_sensitivity := 0.25

var _camera_input_direction := Vector2.ZERO
var _last_movement_direction := Vector3.BACK

func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		event = event as InputEventMouseMotion
		var is_camera_motion := (Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED)
		if is_camera_motion:
			_camera_input_direction = event.screen_relative * mouse_sensitivity


func _physics_process(delta):
	
	if not is_on_floor():
		velocity.y = velocity.y + gravity * delta
	
	#相机移动
	camera_pivot.rotation.x += _camera_input_direction.y * delta
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -PI / 6.0, PI / 3.0)
	camera_pivot.rotation.y -= _camera_input_direction.x * delta
	
	_camera_input_direction = Vector2.ZERO
	
	
	# 正常移动逻辑
	_handle_movement(delta)
	move_and_slide()
	
	# 按下某键激活布娃娃（示例）
	if Input.is_action_just_pressed("ui_accept"):
		_activate_ragdoll()

func _handle_movement(delta):

	var raw_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var forward := camera_3d.global_basis.z
	var right := camera_3d.global_basis.x
	
	var move_direction := forward * raw_input.y + right * raw_input.x
	move_direction.y = 0.0
	move_direction = move_direction.normalized()
	
	velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)


	if move_direction.length() > 0.2:
		_last_movement_direction = move_direction
		var target_angle := Vector3.MODEL_FRONT.signed_angle_to(_last_movement_direction, Vector3.UP)
		skeleton_3d.global_rotation.y = lerp_angle(skeleton_3d.global_rotation.y, target_angle, rotation_speed * delta)
		
func _activate_ragdoll():
	# 1. 停止角色移动控制
	set_physics_process(false)  # 停止 _physics_process
	# 2. 隐藏 CharacterBody3D 的碰撞体（避免与物理骨骼干扰）
	#$CollisionShape3D.disabled = true
	# 3. 开始物理骨骼模拟
	physical_bone_simulator_3d.physical_bones_start_simulation()
	# 4. 可选：停用动画
	#$AnimationTree.active = false
