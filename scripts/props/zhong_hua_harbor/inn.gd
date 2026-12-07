extends StaticBody2D

const REST_TIMELINE := "res://dialogic/timelines/act_01/inn_rest.dtl"
const STORY_VARIABLES := preload("res://scripts/core/story_variables.gd")

@onready var interaction_area: Area2D = $InteractionArea
@onready var prompt: Label = $InteractionPrompt

var _opening_dialogue := false


func _ready() -> void:
	STORY_VARIABLES.ensure_defaults()
	prompt.hide()
	Dialogic.timeline_ended.connect(_on_dialogue_ended)


func _process(_delta: float) -> void:
	prompt.visible = _can_interact()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed("interact") or not _can_interact():
		return
	get_viewport().set_input_as_handled()
	_opening_dialogue = true
	prompt.hide()
	Dialogic.start(REST_TIMELINE)


func _can_interact() -> bool:
	if _opening_dialogue or Dialogic.current_timeline != null:
		return false
	if not Dialogic.VAR.get_variable("Story.asked_levant_directions", false):
		return false
	if Dialogic.VAR.get_variable("Story.rested_at_harbor_inn", false):
		return false
	for body in interaction_area.get_overlapping_bodies():
		if body is AlucaPlayer and body.movement_enabled:
			return true
	return false


func _on_dialogue_ended() -> void:
	_opening_dialogue = false
