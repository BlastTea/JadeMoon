extends Node2D

const REVEALED := "Story.gilang_revealed"
const MITRO_DEFEATED := "Story.chasm_mitro_defeated"
const JADE_COLLECTED := "Story.chasm_jade_collected"
const JADE_POLISHED := "Story.chasm_jade_polished"
const LEVANT := "res://scenes/locations/levant_city.tscn"
const POLISHING := preload("res://scenes/ui/jade_polishing.tscn")

@onready var gate_shape: CollisionShape2D = $ArenaEntrance/CollisionShape2D
@onready var entrance_shape: Shape2D = gate_shape.shape
@onready var entrance_offset: Vector2 = gate_shape.position

var _polishing := false


func _ready() -> void:
	Dialogic.VAR.variable_changed.connect(_on_variable_changed)
	_update_encounter()


func _on_variable_changed(change: Dictionary) -> void:
	if change["variable"] in [REVEALED, MITRO_DEFEATED, JADE_COLLECTED, JADE_POLISHED]:
		_update_encounter()


func _update_encounter() -> void:
	var jade_collected := bool(Dialogic.VAR.get_variable(JADE_COLLECTED, false))
	var jade_polished := bool(Dialogic.VAR.get_variable(JADE_POLISHED, false))
	var defeated := jade_collected or bool(Dialogic.VAR.get_variable(MITRO_DEFEATED, false))
	$Actors/Decoration/Gilang.visible = not defeated
	$Actors/Decoration/Gilang.self_modulate = (
		Color.WHITE if Dialogic.VAR.get_variable(REVEALED, false) else Color("#231e2c")
	)
	$Actors/Decoration/Jade.visible = defeated and not jade_collected
	$ReturnToLevant.destination_path = "" if jade_collected and not jade_polished else LEVANT

	if jade_collected:
		$ArenaEntrance.destination_path = scene_file_path
		$ArenaEntrance.destination_spawn = &"ArenaRetreat"
		$ArenaEntrance.required_story_flag = JADE_COLLECTED
		$ArenaEntrance/InteractionPrompt.text = "NAV_PROMPT_DESCEND"
		gate_shape.set_deferred("shape", $ReturnToLevant/CollisionShape2D.shape)
		gate_shape.set_deferred("position", Vector2(0, -101))
		$ArenaEntrance/InteractionPrompt.position.y = -133.0
	else:
		$ArenaEntrance.destination_path = "" if defeated else "res://scenes/locations/chasm_mitro_arena.tscn"
		$ArenaEntrance.destination_spawn = &"Default"
		$ArenaEntrance.required_story_flag = REVEALED
		$ArenaEntrance/InteractionPrompt.text = "NAV_PROMPT_ARENA"
		gate_shape.set_deferred("shape", entrance_shape)
		gate_shape.set_deferred("position", entrance_offset)
		$ArenaEntrance/InteractionPrompt.position.y = -23.0


func _process(_delta: float) -> void:
	$PolishingTable/InteractionPrompt.visible = _can_polish()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or event.is_echo() or not _can_polish():
		return
	get_viewport().set_input_as_handled()
	var main := get_tree().current_scene
	_polishing = true
	main._set_party_movement(false)
	main.location_music.play_cue(&"polishing")
	var minigame := POLISHING.instantiate()
	$PolishingOverlay.add_child(minigame)
	var polished: bool = await minigame.finished
	if polished:
		Dialogic.VAR.set_variable(JADE_POLISHED, true)
	_polishing = false
	main.location_music.play_location(scene_file_path)
	main._set_party_movement(true)


func _can_polish() -> bool:
	if _polishing or Dialogic.current_timeline != null:
		return false
	if not Dialogic.VAR.get_variable(JADE_COLLECTED, false) or Dialogic.VAR.get_variable(JADE_POLISHED, false):
		return false
	for body in $PolishingTable.get_overlapping_bodies():
		if body is AlucaPlayer and body.movement_enabled:
			return true
	return false
