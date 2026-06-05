extends CharacterBody3D

@onready var skeleton_3d: Skeleton3D = $Skeleton3D
@onready var physical_bone_simulator_3d: PhysicalBoneSimulator3D = $Skeleton3D/PhysicalBoneSimulator3D
@onready var camera_pivot: Node3D = %CameraPivot
@onready var camera_3d: Camera3D = %Camera3D
@onready var left_foot_target: Marker3D = %LeftFootTarget
@onready var right_foot_target: Marker3D = %RightFootTarget

@export_group("Camera")
@export_range(0.0, 1.0) var mouse_sensitivity := 0.25

@export_group("Breath")
@export var breath_amount := 5.0
@export var breath_speed := 1.0

@export_group("Feet")
@export var foot_lift_height := 0.4
@export var foot_lift_speed := 10.0
@export var step_forward_distance := 0.3
@export var step_hip_shift := 0.15

var _is_ragdoll_full := false
var _camera_input_direction := Vector2.ZERO
var _breath_time := 0.0

var _bone_hip: int = -1
var _bone_spine: int = -1
var _bone_chest: int = -1

# 每只脚当前的 resting 位置（落脚后动态更新）
var _left_rest_y: float = 0.0
var _right_rest_y: float = 0.0
var _left_rest_z: float = 0.0
var _right_rest_z: float = 0.0

# lerp 过渡状态
var _left_cur_y: float = 0.0
var _left_cur_z: float = 0.0
var _right_cur_y: float = 0.0
var _right_cur_z: float = 0.0

# 上一帧按键状态（检测松开瞬间）
var _was_left_pressed := false
var _was_right_pressed := false

# 髋部累积前移（只在落脚瞬间累加，不归零）
var _hip_accum_z: float = 0.0
var _hip_rest_global: Transform3D = Transform3D.IDENTITY

func _ready() -> void:
	_bone_hip   = skeleton_3d.find_bone("DEF-HIP")
	_bone_spine = skeleton_3d.find_bone("DEF-SPINE")
	_bone_chest = skeleton_3d.find_bone("DEF-CHEST")

	left_foot_target.position = Vector3(0.591, 0.0, 0.0)
	right_foot_target.position = Vector3(-0.599, 0.0, 0.0)

	_left_rest_y = left_foot_target.position.y
	_right_rest_y = right_foot_target.position.y
	_left_rest_z = left_foot_target.position.z
	_right_rest_z = right_foot_target.position.z

	_left_cur_y = _left_rest_y
	_left_cur_z = _left_rest_z
	_right_cur_y = _right_rest_y
	_right_cur_z = _right_rest_z

	_hip_rest_global = skeleton_3d.get_bone_global_pose(_bone_hip)
	_hip_accum_z = 0.0

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _toggle_ragdoll() -> void:
	if _is_ragdoll_full:
		physical_bone_simulator_3d.physical_bones_stop_simulation()
		_is_ragdoll_full = false
	else:
		physical_bone_simulator_3d.physical_bones_start_simulation()
		_is_ragdoll_full = true


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			_camera_input_direction = (event as InputEventMouseMotion).screen_relative * mouse_sensitivity


func _physics_process(delta: float) -> void:
	camera_pivot.rotation.x += _camera_input_direction.y * delta
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -PI / 6.0, PI / 3.0)
	camera_pivot.rotation.y -= _camera_input_direction.x * delta
	_camera_input_direction = Vector2.ZERO

	if not _is_ragdoll_full:
		_animate_breath(delta)

	_update_feet(delta)

	if Input.is_action_just_pressed("ui_accept"):
		_toggle_ragdoll()


func _update_feet(delta: float) -> void:
	var left_pressed: bool = Input.is_action_pressed("left_click")
	var right_pressed: bool = Input.is_action_pressed("right_click")

	# === 检测落脚瞬间（松开那一刻）→ 更新 resting ===
	if _was_left_pressed and not left_pressed:
		_left_rest_z = _left_cur_z
		_hip_accum_z += step_hip_shift

	if _was_right_pressed and not right_pressed:
		_right_rest_z = _right_cur_z
		_hip_accum_z += step_hip_shift

	_was_left_pressed = left_pressed
	_was_right_pressed = right_pressed

	# === 左脚 ===
	var left_target_y: float = _left_rest_y + foot_lift_height if left_pressed else _left_rest_y
	var left_target_z: float = _left_rest_z + step_forward_distance if left_pressed else _left_rest_z
	_left_cur_y = lerpf(_left_cur_y, left_target_y, foot_lift_speed * delta)
	_left_cur_z = lerpf(_left_cur_z, left_target_z, foot_lift_speed * delta)
	left_foot_target.position.y = _left_cur_y
	left_foot_target.position.z = _left_cur_z

	# === 右脚 ===
	var right_target_y: float = _right_rest_y + foot_lift_height if right_pressed else _right_rest_y
	var right_target_z: float = _right_rest_z + step_forward_distance if right_pressed else _right_rest_z
	_right_cur_y = lerpf(_right_cur_y, right_target_y, foot_lift_speed * delta)
	_right_cur_z = lerpf(_right_cur_z, right_target_z, foot_lift_speed * delta)
	right_foot_target.position.y = _right_cur_y
	right_foot_target.position.z = _right_cur_z

	# === 髋部（落脚瞬间累积，松开后保持） ===
	if _bone_hip >= 0:
		if absf(_hip_accum_z) > 0.001:
			var pose := skeleton_3d.get_bone_global_pose(_bone_hip)
			pose.origin = _hip_rest_global.origin + Vector3(0.0, 0.0, _hip_accum_z)
			skeleton_3d.set_bone_global_pose_override(_bone_hip, pose, 1.0, true)
		else:
			skeleton_3d.clear_bones_global_pose_override()


func _safe_euler(x: float, y: float, z: float) -> Quaternion:
	if absf(x) < 0.0001 and absf(y) < 0.0001 and absf(z) < 0.0001:
		return Quaternion.IDENTITY
	return Quaternion.from_euler(Vector3(x, y, z))


func _animate_breath(delta: float) -> void:
	_breath_time += delta

	var t: float = _breath_time * breath_speed
	var bx: float = deg_to_rad(sin(t) * breath_amount)
	var bz: float = deg_to_rad(sin(t * 1.4 + 0.7) * breath_amount * 0.6)

	if _bone_hip >= 0:
		skeleton_3d.set_bone_pose_rotation(_bone_hip, _safe_euler(bx * 0.4, 0.0, bz * 0.4))

	if _bone_spine >= 0:
		skeleton_3d.set_bone_pose_rotation(_bone_spine, _safe_euler(bx * 0.8, 0.0, bz * 0.6))

	if _bone_chest >= 0:
		skeleton_3d.set_bone_pose_rotation(_bone_chest, _safe_euler(bx * 1.2, 0.0, bz * 1.2))
