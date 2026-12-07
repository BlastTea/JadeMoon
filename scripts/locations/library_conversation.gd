extends Area2D

@export_file("*.dtl") var timeline_path: String
@export var required_story_flag: String
@export var completed_story_flag: String

@onready var prompt: Label = $InteractionPrompt


func _process(_delta: float) -> void:
	prompt.visible = _can_interact()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo() and _can_interact():
		get_viewport().set_input_as_handled()
		Dialogic.start(timeline_path)



func _can_interact() -> bool:
	if Dialogic.current_timeline != null:
		return false

	for body in get_overlapping_bodies():
		if body is AlucaPlayer and body.movement_enabled:
			var story_requirement_met: bool = (
				required_story_flag.is_empty()
				or Dialogic.VAR.get_variable(required_story_flag, false)
			)
			var story_not_completed: bool = (
				not Dialogic.VAR.get_variable(completed_story_flag, false)
			)
			return story_requirement_met and story_not_completed

	return false
