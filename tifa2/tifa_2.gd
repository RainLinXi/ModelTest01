extends Node3D
@onready var skeleton_3d: Skeleton3D = $骨架/Skeleton3D
@onready var marker_3d_left_foot: Marker3D = $骨架/Skeleton3D/Marker3D_LeftFoot
@onready var marker_3d_left_foot_vector: Marker3D = $骨架/Skeleton3D/Marker3D_LeftFootVector
@onready var marker_3d_left_foot_target: Marker3D = $骨架/Skeleton3D/Marker3D_LeftFootTarget
@onready var marker_3d_left_foot_base: Marker3D = $骨架/Skeleton3D/Marker3D_LeftFootBase


func _ready() -> void:
	marker_3d_left_foot.set_position(marker_3d_left_foot_base.get_position())
	pass
	
func _process(delta: float) -> void:
	marker_3d_left_foot.position = marker_3d_left_foot.position.lerp(marker_3d_left_foot_target.position, delta * 3)
