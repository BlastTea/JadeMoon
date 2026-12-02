class_name LunaFollower
extends CharacterBody2D

@export var move_speed: float = 120.0
@export_range(8.0, 128.0, 1.0) var follow_distance: float = 40.0
@export_range(0.1, 8.0, 0.1) var sample_distance: float = 0.5

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

const DIRECTIONS = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const POINT_EPSILON: float = 0.01

var movement_enabled: bool = true
var facing_direction: Vector2 = Vector2.UP
var target: AlucaPlayer
var _trail: Array[Vector2] = []

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_update_animation(false)

func start_following(player: AlucaPlayer) -> void:
	if is_instance_valid(target):
		remove_collision_exception_with(target)
		target.remove_collision_exception_with(self)

	target = player
	_trail.clear()
	velocity = Vector2.ZERO

	if not is_instance_valid(target):
		return

	# Record Aluca after his own physics movement has finished.
	process_physics_priority = target.process_physics_priority + 1
	add_collision_exception_with(target)
	target.add_collision_exception_with(self)
	_trail.append(target.global_position)
	facing_direction = target.facing_direction
	_update_animation(false)

func set_movement_enabled(enabled: bool) -> void:
	movement_enabled = enabled
	if not enabled:
		velocity = Vector2.ZERO
		if is_node_ready():
			_update_animation(false)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or delta <= 0.0:
		_stop()
		return

	_record_target_position()

	if not movement_enabled or not target.movement_enabled:
		_stop()
		return

	var remaining := _remaining_distance()
	if remaining <= follow_distance + POINT_EPSILON:
		_stop()
		return

	var before := global_position
	var budget := minf(move_speed * delta, remaining - follow_distance)

	# Consume multiple short segments so sampling does not slow Luna down.
	while budget > POINT_EPSILON and not _trail.is_empty():
		var point: Vector2 = _trail[0]
		var offset := point - global_position
		var distance := offset.length()

		if distance <= POINT_EPSILON:
			_trail.pop_front()
			continue

		var step := minf(distance, budget)
		velocity = offset / distance * (step / delta)
		move_and_slide()
		budget -= step

		if global_position.distance_to(point) > POINT_EPSILON:
			break
		_trail.pop_front()

	var displacement := global_position - before
	if displacement.length() > POINT_EPSILON:
		facing_direction = displacement.normalized()
		_update_animation(true)
	else:
		_stop()

func _record_target_position() -> void:
	var position_to_record := target.global_position
	if _trail.is_empty() or _trail.back().distance_to(position_to_record) >= sample_distance:
		_trail.append(position_to_record)

func _remaining_distance() -> float:
	var distance: float = 0.0
	var previous := global_position
	for point in _trail:
		distance += previous.distance_to(point)
		previous = point
	return distance

func _stop() -> void:
	velocity = Vector2.ZERO
	_update_animation(false)

func _update_animation(moving: bool) -> void:
	var direction_index := wrapi(roundi(facing_direction.angle() / (PI / 4.0)), 0, 8)
	var prefix := "walk" if moving else "idle"
	var animation_name := StringName("%s_%s" % [prefix, DIRECTIONS[direction_index]])
	if sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)
