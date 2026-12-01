extends StaticBody2D

const NOTICE_TIMELINE = "res://dialogic/timelines/act_01/competition_notice.dtl"

@onready var interaction_area: Area2D = $InteractionArea
@onready var prompt: Label = $InteractionPrompt

var _nearby_player: AlucaPlayer
var _opening_dialogoue: bool = false

func _ready() -> void:
	prompt.hide()
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	Dialogic.timeline_ended.connect(_on_dialogue_ended)

func _process(_delta: float) -> void:
	prompt.visible = _can_interact()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return

	if not _can_interact():
		return

	get_viewport().set_input_as_handled()
	_opening_dialogoue = true
	prompt.hide()

	Dialogic.start(NOTICE_TIMELINE)

func _can_interact() -> bool:
	return (is_instance_valid(_nearby_player) and _nearby_player.movement_enabled and not _opening_dialogoue and Dialogic.current_timeline == null)

func _on_body_entered(body: Node2D) -> void:
	if body is AlucaPlayer:
		_nearby_player = body as AlucaPlayer

func _on_body_exited(body: Node2D) -> void:
	if body == _nearby_player:
		_nearby_player = null

func _on_dialogue_ended() -> void:
	_opening_dialogoue = false
