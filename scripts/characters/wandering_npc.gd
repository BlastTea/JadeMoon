extends CharacterBody2D

const DIRECTIONS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const ARRIVAL_DISTANCE := 1.0

@export var movement_enabled := true
@export_range(1.0, 200.0, 1.0) var move_speed: float = 45.0
@export_node_path("Node2D") var route_path: NodePath
@export_range(0.0, 10.0, 0.1) var pause_min: float = 1.0
@export_range(0.0, 10.0, 0.1) var pause_max: float = 3.0
@export var pause_during_dialogue := true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing_direction := Vector2.DOWN
var _points: Array[Marker2D] = []
var _target_index := 0
var _route_step := 1
var _wait_left: float = 0.0
var _blocked_time: float = 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_random.randomize()
	if not route_path.is_empty():
		var route := get_node_or_null(route_path)
		if route != null:
			for point in route.get_children():
				if point is Marker2D:
					_points.append(point)
	_wait_left = _random.randf_range(pause_min, maxf(pause_min, pause_max))
	_stop()


func set_movement_enabled(enabled: bool) -> void:
	movement_enabled = enabled
	if not enabled and is_node_ready():
		_stop()


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	if not movement_enabled or _points.is_empty() or not is_visible_in_tree():
		_stop()
		return
	if pause_during_dialogue and Dialogic.current_timeline != null:
		_stop()
		return
	if _wait_left > 0.0:
		_wait_left -= delta
		_stop()
		return

	var offset := _points[_target_index].global_position - global_position
	if offset.length() <= ARRIVAL_DISTANCE:
		_reached_point()
		return
	facing_direction = offset.normalized()
	velocity = facing_direction * minf(move_speed, offset.length() / delta)
	var before := global_position
	move_and_slide()
	var moved := global_position.distance_to(before) > 0.01
	_update_animation(moved)
	_blocked_time = 0.0 if moved else _blocked_time + delta

	if global_position.distance_to(_points[_target_index].global_position) <= ARRIVAL_DISTANCE:
		_reached_point()
	elif _blocked_time >= 1.0:
		# Retrace the clear segment instead of cutting across the next corner.
		_route_step *= -1
		_target_index = wrapi(_target_index + _route_step, 0, _points.size())
		_pause()


func _reached_point() -> void:
	_target_index = wrapi(_target_index + _route_step, 0, _points.size())
	facing_direction = Vector2.from_angle(_random.randi_range(0, 7) * PI / 4.0)
	_pause()


func _pause() -> void:
	_blocked_time = 0.0
	_wait_left = _random.randf_range(pause_min, maxf(pause_min, pause_max))
	_stop()


func _stop() -> void:
	velocity = Vector2.ZERO
	_update_animation(false)


func _update_animation(moving: bool) -> void:
	var index := wrapi(roundi(facing_direction.angle() / (PI / 4.0)), 0, 8)
	var prefix := "walk" if moving else "idle"
	var animation_name := StringName("%s_%s" % [prefix, DIRECTIONS[index]])
	if sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)
