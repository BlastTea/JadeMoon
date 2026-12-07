extends "res://scripts/locations/location_exit.gd"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed("interact") or not _can_interact():
		return
	var main := get_tree().current_scene
	if is_instance_valid(main) and main.has_method("travel_by_boat"):
		get_viewport().set_input_as_handled()
		main.call(&"travel_by_boat", load(destination_path) as PackedScene, destination_spawn)
