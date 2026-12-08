extends Node2D

signal location_transition_finished

const PLAYER_SCENE := preload("res://scenes/characters/aluca.tscn")
const LUNA_SCENE := preload("res://scenes/characters/luna.tscn")
const STORY_VARIABLES := preload("res://scripts/core/story_variables.gd")
const STORY_FRAMES := preload("res://scenes/ui/story_frames.tscn")
const LOCATION_MUSIC := preload("res://scripts/core/location_music.gd")
const ENDING_TITLES := {
	1: "STORY_FRAME_02_TITLE",
	2: "STORY_FRAME_04_TITLE",
	3: "STORY_FRAME_06_TITLE",
	4: "STORY_FRAME_08_TITLE",
}

@export var starting_location: PackedScene = preload("res://scenes/locations/zhong_hua_harbor.tscn")

@onready var location_root: Node2D = $LocationRoot
@onready var transition_layer: CanvasLayer = $TransitionLayer
@onready var transition_overlay: ColorRect = $TransitionLayer/Overlay
@onready var transition_caption: Label = $TransitionLayer/Overlay/Caption

@export_range(0.1, 3.0, 0.1) var fade_duration: float = 0.6

var player: AlucaPlayer
var luna: LunaFollower
var current_location: Node2D
var location_music: LOCATION_MUSIC
var location_transition_active := false
var _cinematic_active := false
var _dialogue_active := false

func _ready() -> void:
	location_music = LOCATION_MUSIC.new()
	add_child(location_music)
	Dialogic.timeline_started.connect(_on_dialogue_started)
	Dialogic.timeline_ended.connect(_on_dialogue_ended)
	$Ending/Backdrop/Center/Content/MainMenu.pressed.connect(_return_to_main_menu)
	call_deferred("_start_game")

func _start_game() -> void:
	if not change_location(starting_location):
		return
	if current_location.has_method("get_arrival_timeline"):
		var timeline: String = current_location.call(&"get_arrival_timeline")
		if not timeline.is_empty():
			Dialogic.start(timeline)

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

	STORY_VARIABLES.ensure_defaults()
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
	location_music.play_location(current_location.scene_file_path)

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
	_refresh_party_movement()
	return true

func begin_cinematic() -> bool:
	if _cinematic_active:
		return false
	_cinematic_active = true
	_refresh_party_movement()
	return true

func end_cinematic() -> void:
	_cinematic_active = false
	_refresh_party_movement()

func fade_to_black(caption: String = "") -> void:
	transition_caption.hide()
	transition_caption.text = caption
	transition_layer.show()
	var tween := create_tween()
	tween.tween_property(transition_overlay, "modulate:a", 1.0, fade_duration)
	await tween.finished
	transition_caption.visible = not caption.is_empty()

func fade_from_black(keep_caption := false) -> void:
	if not keep_caption:
		transition_caption.hide()
	var tween := create_tween()
	tween.tween_property(transition_overlay, "modulate:a", 0.0, fade_duration)
	await tween.finished
	transition_caption.hide()
	transition_layer.hide()

func travel_by_boat(path: String, spawn_name: StringName = &"Default") -> bool:
	if path.is_empty() or Dialogic.current_timeline != null:
		return false
	if not is_instance_valid(current_location) or not current_location.has_method("prepare_boat_departure"):
		return false
	if not begin_cinematic():
		return false

	var ready_to_depart: bool = await current_location.call(&"prepare_boat_departure")
	if not ready_to_depart:
		end_cinematic()
		return false

	var changed := await _load_location(path, spawn_name)
	if not changed and current_location.has_method("cancel_boat_departure"):
		current_location.call(&"cancel_boat_departure")
	end_cinematic()
	return changed

func travel_to_location(path: String, spawn_name: StringName = &"Default") -> bool:
	if path.is_empty() or Dialogic.current_timeline != null or not begin_cinematic():
		return false
	var changed := await _load_location(path, spawn_name)
	end_cinematic()
	return changed

func _load_location(path: String, spawn_name: StringName) -> bool:
	location_transition_active = true
	var load_error := ResourceLoader.load_threaded_request(path, "PackedScene")
	await fade_to_black(tr("STORY_LOADING_LOCATION"))
	var scene: PackedScene
	if load_error == OK:
		var status := ResourceLoader.load_threaded_get_status(path)
		while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
			status = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			scene = ResourceLoader.load_threaded_get(path) as PackedScene
	else:
		push_error("Could not request location: %s (%s)." % [path, error_string(load_error)])
	var changed := change_location(scene, spawn_name)
	await get_tree().process_frame
	await fade_from_black(true)
	location_transition_active = false
	location_transition_finished.emit()
	return changed

func _refresh_party_movement() -> void:
	var party_in_control := not is_instance_valid(current_location) or not current_location.is_in_group(&"combat_arena")
	_set_party_movement(party_in_control and not _cinematic_active and not _dialogue_active)

func _set_party_movement(enabled: bool) -> void:
	if is_instance_valid(player):
		player.set_movement_enabled(enabled)
	if is_instance_valid(luna):
		luna.set_movement_enabled(enabled)

func _on_dialogue_started() -> void:
	_dialogue_active = true
	_refresh_party_movement()

func _on_dialogue_ended() -> void:
	_dialogue_active = false
	if Dialogic.VAR.get_variable("Story.jade_moon_completed", false):
		_cinematic_active = true
		_refresh_party_movement()
		location_music.play_cue(&"ending")
		var ending := int(Dialogic.VAR.get_variable("Story.jade_moon_ending", 0))
		if ENDING_TITLES.has(ending):
			var story := STORY_FRAMES.instantiate()
			add_child(story)
			story.play_ending(ending)
			await story.finished
		$Ending/Backdrop/Center/Content/Conclusion.text = tr("STORY_THE_END") + "\n" + tr(ENDING_TITLES.get(ending, ""))
		$Ending.show()
		$Ending/Backdrop/Center/Content/MainMenu.grab_focus()
		return
	_refresh_party_movement()


func _return_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/core/main_menu.tscn")
