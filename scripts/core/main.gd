extends Node2D

const PLAYER_SCENE := preload("res://scenes/characters/aluca.tscn")

@export var starting_location: PackedScene = preload("res://scenes/locations/zhong_hua_harbor.tscn")

@onready var location_root: Node2D = $LocationRoot

var player: AlucaPlayer
var current_location: Node2D

func _ready() -> void:
	Dialogic.timeline_started.connect(_on_dialogue_started)
	Dialogic.timeline_ended.connect(_on_dialogue_ended)
	call_deferred("_start_game")

func _start_game() -> void:
	if not change_location(starting_location):
		return

	player.set_movement_enabled(false)

	Dialogic.start("res://dialogic/timelines/act_01/festival_intro.dtl")

func change_location(scene: PackedScene, spawn_name: StringName = &"Default") -> bool:
	if scene == null:
		push_error("Location not yet entered.")
		return false

	if Dialogic.current_timeline != null:
		return false

	var instance := scene.instantiate()
	var actors := instance.get_node_or_null("Actors") as Node2D
	var spawn := instance.get_node_or_null("SpawnPoints/%s" % spawn_name) as Marker2D

	if not instance is Node2D or actors == null or spawn == null:
		push_error("The location must have Actors and a spawn point: %s" % spawn_name)
		instance.free()
		return false

	if not is_instance_valid(player):
		player = PLAYER_SCENE.instantiate() as AlucaPlayer

	player.set_movement_enabled(false)

	if player.get_parent() != null:
		player.reparent(location_root)

	if is_instance_valid(current_location):
		location_root.remove_child(current_location)
		current_location.queue_free()

	location_root.add_child(instance)
	current_location = instance as Node2D

	if player.get_parent() == null:
		actors.add_child(player)
	else:
		player.reparent(actors)

	player.global_position = spawn.global_position
	player.get_node("Camera2D").reset_smoothing()
	player.set_movement_enabled(true)

	return true

func _on_dialogue_started() -> void:
	if is_instance_valid(player):
		player.set_movement_enabled(false)

func _on_dialogue_ended() -> void:
	if is_instance_valid(player):
		player.set_movement_enabled(true)
