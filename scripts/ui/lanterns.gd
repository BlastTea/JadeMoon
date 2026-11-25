extends Node2D

@export var lantern_scene: PackedScene

@export var min_spawn_interval: float = 1.6
@export var max_spawn_interval: float = 3.2

@export var max_lantern_count: int = 6

@export var spawn_x_min_ratio: float = 0.62
@export var spawn_x_max_ratio: float = 0.90
@export var spawn_y_offset: float = 80.0

var _spawn_timer: float = 0.0

func _ready() -> void:
	randomize()
	_reset_spawn_timer()

func _process(delta: float) -> void:
	_spawn_timer -= delta

	if _spawn_timer <= 0.0:
		if get_child_count() < max_lantern_count:
			_spawn_lantern()
		_reset_spawn_timer()

func _reset_spawn_timer() -> void:
	_spawn_timer = randf_range(min_spawn_interval, max_spawn_interval)

func _spawn_lantern() -> void:
	if lantern_scene == null:
		return

	var lantern = lantern_scene.instantiate()
	var viewport_size := get_viewport_rect().size

	var spawn_x := randf_range(
		viewport_size.x * spawn_x_min_ratio,
		viewport_size.x * spawn_x_max_ratio
	)

	var spawn_y := viewport_size.y + spawn_y_offset + randf_range(0.0, 60.0)

	lantern.global_position = Vector2(spawn_x, spawn_y)
	add_child(lantern)
