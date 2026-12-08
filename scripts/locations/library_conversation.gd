extends Area2D

@export_file("*.dtl") var timeline_path: String
@export var required_story_flag: String
@export var second_required_story_flag: String
@export var completed_story_flag: String
@export_file("*.dtl") var follow_up_timeline_path: String
@export var follow_up_required_story_flag: String
@export var follow_up_completed_story_flag: String
@export var follow_up_prompt: String

@onready var prompt: Label = $InteractionPrompt
@onready var initial_prompt: String = prompt.text


func _process(_delta: float) -> void:
	var available_timeline := _available_timeline()
	prompt.visible = not available_timeline.is_empty() and _player_is_nearby()
	if prompt.visible:
		prompt.text = follow_up_prompt if available_timeline == follow_up_timeline_path else initial_prompt


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or event.is_echo():
		return
	var available_timeline := _available_timeline()
	if available_timeline.is_empty() or not _player_is_nearby():
		return
	get_viewport().set_input_as_handled()
	Dialogic.start(available_timeline)


func _available_timeline() -> String:
	if Dialogic.current_timeline != null:
		return ""
	if not follow_up_timeline_path.is_empty() and _flag_is_set(follow_up_required_story_flag):
		return "" if _flag_is_set(follow_up_completed_story_flag) else follow_up_timeline_path
	if not required_story_flag.is_empty() and not _flag_is_set(required_story_flag):
		return ""
	if not second_required_story_flag.is_empty() and not _flag_is_set(second_required_story_flag):
		return ""
	return "" if _flag_is_set(completed_story_flag) else timeline_path


func _flag_is_set(flag: String) -> bool:
	return not flag.is_empty() and bool(Dialogic.VAR.get_variable(flag, false))


func _player_is_nearby() -> bool:
	for body in get_overlapping_bodies():
		if body is AlucaPlayer and body.movement_enabled:
			return true
	return false
