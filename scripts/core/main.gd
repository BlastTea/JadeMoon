extends Node2D

const PLAYER_SCENE := preload("res://scenes/characters/aluca.tscn")
const LUNA_SCENE := preload("res://scenes/characters/luna.tscn")

@export var starting_location: PackedScene = preload("res://scenes/locations/zhong_hua_harbor.tscn")

@onready var location_root: Node2D = $LocationRoot

var player: AlucaPlayer
var luna: LunaFollower
var current_location: Node2D

func _ready() -> void:
	Dialogic.timeline_started.connect(_on_dialogue_started)
	Dialogic.timeline_ended.connect(_on_dialogue_ended)
	call_deferred("_start_game")

func _start_game() -> void:
	if not change_location(starting_location):
		return
	_set_party_movement(false)
	Dialogic.start("res://dialogic/timelines/act_01/we_have_just_arrived.dtl")

func change_location(scene: PackedScene, spawn_name: StringName = &"Default") -> bool:
	if scene == null:
		push_error("Location not yet entered.")
		return false

	if Dialogic.current_timeline != null:
		return false

	var instance := scene.instantiate()
	if not instance is Node2D:
		instance.free()
		push_error("The location root must be Node2D.")
		return false

	var actors := instance.get_node_or_null("Actors") as Node2D
	var spawn := instance.get_node_or_null("SpawnPoints/%s" % spawn_name) as Marker2D
	var luna_spawn := instance.get_node_or_null("SpawnPoints/%sLuna" % spawn_name) as Marker2D
	if actors == null or spawn == null or luna_spawn == null:
		instance.free()
		push_error("The location needs Actors and spawn markers: %s, %sLuna." % [spawn_name, spawn_name])
		return false

	if not is_instance_valid(player):
		player = PLAYER_SCENE.instantiate() as AlucaPlayer
	if not is_instance_valid(luna):
		luna = LUNA_SCENE.instantiate() as LunaFollower

	_set_party_movement(false)

	# Keep both characters alive before freeing the previous location.
	if player.get_parent() != null:
		player.reparent(location_root)
	if luna.get_parent() != null:
		luna.reparent(location_root)

	if is_instance_valid(current_location):
		location_root.remove_child(current_location)
		current_location.queue_free()

	location_root.add_child(instance)
	current_location = instance as Node2D

	if player.get_parent() == null:
		actors.add_child(player)
	else:
		player.reparent(actors)

	if luna.get_parent() == null:
		actors.add_child(luna)
	else:
		luna.reparent(actors)

	player.global_position = spawn.global_position
	luna.global_position = luna_spawn.global_position
	player.reset_physics_interpolation()
	luna.reset_physics_interpolation()
	player.get_node("Camera2D").reset_smoothing()
	luna.start_following(player)
	_set_party_movement(true)
	return true

func _set_party_movement(enabled: bool) -> void:
	if is_instance_valid(player):
		player.set_movement_enabled(enabled)
	if is_instance_valid(luna):
		luna.set_movement_enabled(enabled)

func _on_dialogue_started() -> void:
	_set_party_movement(false)

func _on_dialogue_ended() -> void:
	_set_party_movement(true)
