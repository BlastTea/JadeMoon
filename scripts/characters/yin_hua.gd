class_name YinHuaNPC
extends CharacterBody2D

signal movement_finished(reached: bool)

@export_range(1.0, 300.0, 1.0) var move_speed: float = 100.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_area: Area2D = $InteractionArea
@onready var prompt: Label = $InteractionPrompt

const DIRECTIONS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const ARRIVAL_DISTANCE: float = 0.5
const DIRECTIONS_TIMELINE := "res://dialogic/timelines/act_01/yin_hua_directions.dtl"

var facing_direction: Vector2 = Vector2.LEFT
var interaction_enabled := false
var _destination: Vector2
var _moving := false
var _time_left: float = 0.0
var _blocked_time: float = 0.0
var _nearby_player: AlucaPlayer
var _opening_dialogue := false


func _ready() -> void:
	_update_animation(false)
	prompt.hide()
	interaction_area.body_entered.connect(_on_interaction_body_entered)
	interaction_area.body_exited.connect(_on_interaction_body_exited)
	Dialogic.timeline_ended.connect(_on_timeline_ended)


func set_interaction_enabled(enabled: bool) -> void:
	interaction_enabled = enabled
	if is_node_ready():
		prompt.visible = _can_interact()


func _process(_delta: float) -> void:
	prompt.visible = _can_interact()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or event.is_echo() or not _can_interact():
		return
	get_viewport().set_input_as_handled()
	_opening_dialogue = true
	prompt.hide()
	face_towards(_nearby_player.global_position)
	Dialogic.start(DIRECTIONS_TIMELINE)


func _can_interact() -> bool:
	return (interaction_enabled and is_visible_in_tree() and not _moving
		and not _opening_dialogue and is_instance_valid(_nearby_player)
		and _nearby_player.movement_enabled and Dialogic.current_timeline == null)


func _on_interaction_body_entered(body: Node2D) -> void:
	if body is AlucaPlayer:
		_nearby_player = body


func _on_interaction_body_exited(body: Node2D) -> void:
	if body == _nearby_player:
		_nearby_player = null


func _on_timeline_ended() -> void:
	if _opening_dialogue:
		_opening_dialogue = false
		face_towards(global_position + Vector2.LEFT)


func walk_to(destination: Vector2) -> bool:
	stop()
	if global_position.distance_to(destination) <= ARRIVAL_DISTANCE:
		return true
	_destination = destination
	_time_left = global_position.distance_to(destination) / move_speed + 3.0
	_blocked_time = 0.0
	_moving = true
	return await movement_finished


func stop() -> void:
	if _moving:
		_finish_movement(false)
	else:
		velocity = Vector2.ZERO
		if is_node_ready():
			_update_animation(false)


func face_towards(point: Vector2) -> void:
	var direction := point - global_position
	if not direction.is_zero_approx():
		facing_direction = direction.normalized()
	_update_animation(false)


func _physics_process(delta: float) -> void:
	if not _moving or delta <= 0.0:
		return

	var offset := _destination - global_position
	if offset.length() <= ARRIVAL_DISTANCE:
		_finish_movement(true)
		return

	facing_direction = offset.normalized()
	velocity = facing_direction * minf(move_speed, offset.length() / delta)
	var before := global_position
	move_and_slide()
	var moved := global_position.distance_to(before) > 0.01
	_update_animation(moved)
	_blocked_time = 0.0 if moved else _blocked_time + delta
	_time_left -= delta
	if global_position.distance_to(_destination) <= ARRIVAL_DISTANCE:
		_finish_movement(true)
	elif _blocked_time >= 1.0 or _time_left <= 0.0:
		_finish_movement(false)


func _finish_movement(reached: bool) -> void:
	_moving = false
	velocity = Vector2.ZERO
	_update_animation(false)
	movement_finished.emit(reached)


func _update_animation(moving: bool) -> void:
	var index := wrapi(roundi(facing_direction.angle() / (PI / 4.0)), 0, 8)
	var prefix := "walk" if moving else "idle"
	var animation_name := StringName("%s_%s" % [prefix, DIRECTIONS[index]])
	if sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)
