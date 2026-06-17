extends Node2D

const CircleQueue = preload("uid://qc2pdayyr0ep")


const MAX_LINES : int = 6
var center : Vector2

var bounding_area : Sprite2D
var beats_root : Node2D
var lines : CircleQueue

var lines_counter : int = 6
var is_moving : bool = false

@export var beat_speed : int = 130 # pixel/s

func _ready() -> void:
	lines = CircleQueue.new(16)
	center = get_viewport().get_visible_rect().size / 2.0
	generate_bounding_area()
	BeatController.begin.connect(_on_begin)
	BeatController.checked.connect(_on_checked)
	BeatController.failed.connect(_on_failed)

func _physics_process(delta: float) -> void:
	if is_moving:
		beats_root.position.x -= beat_speed * (BeatManager._delta_time / 1000.0)

func generate_bounding_area() -> Sprite2D:
	var sprite = Sprite2D.new()
	var img = Image.create(BeatController.good_window * beat_speed * 2, 160, false, Image.FORMAT_RGBA8)
	img.fill(Color.DARK_SEA_GREEN)
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.position = Vector2(center.x, 300)
	sprite.modulate.a = 0.5
	add_child(sprite)
	return sprite

func generate_line(xpos: int) -> Sprite2D:
	var sprite = Sprite2D.new()
	var img = Image.create(2, 160, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.position = Vector2(xpos, 300)
	return sprite

func generate_lines() -> void:
	for i in range(1, MAX_LINES):
		var beat := BeatController.sampler(i)
		var node := generate_line(beat * beat_speed) as Node2D
		lines.push(node)
		beats_root.add_child(node)

func _on_begin() -> void:
	beats_root = Node2D.new()
	add_child(beats_root)
	generate_lines()
	beats_root.position.x = center.x
	is_moving = true

func _on_checked(cnt: int) -> void:
	beats_root.remove_child(lines.pop())
	
	var beat := BeatController.sampler(lines_counter)
	var node := generate_line(beat * beat_speed) as Node2D
	lines.push(node)
	beats_root.add_child(node)
	lines_counter += 1

func _on_failed() -> void:
	is_moving = false
	lines.clear()
	remove_child(beats_root)
	lines_counter = 6
