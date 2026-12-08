extends Area2D

@export_file("*.tscn") var destination_path: String
@export var destination_spawn: StringName = &"Default"
@export var required_story_flag: String

@onready var prompt := get_node_or_null("InteractionPrompt") as Label


func _process(_delta: float) -> void:
	if prompt != null:
		prompt.visible = _can_interact()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed("interact") or not _can_interact():
		return

	var main := get_tree().current_scene
	if is_instance_valid(main) and main.has_method("travel_to_location"):
		get_viewport().set_input_as_handled()
		main.call(&"travel_to_location", destination_path, destination_spawn)


func _can_interact() -> bool:
	if destination_path.is_empty() or Dialogic.current_timeline != null:
		return false
	for body in get_overlapping_bodies():
		if body is AlucaPlayer and body.movement_enabled:
			return required_story_flag.is_empty() or Dialogic.VAR.get_variable(required_story_flag, false)
	return false
