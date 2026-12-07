extends Node2D

const REVEALED := "Story.gilang_revealed"
const MITRO_DEFEATED := "Story.chasm_mitro_defeated"
const JADE_COLLECTED := "Story.chasm_jade_collected"


func _ready() -> void:
	Dialogic.VAR.variable_changed.connect(_on_variable_changed)
	_update_encounter()


func _on_variable_changed(change: Dictionary) -> void:
	if change["variable"] in [REVEALED, MITRO_DEFEATED, JADE_COLLECTED]:
		_update_encounter()


func _update_encounter() -> void:
	var defeated := bool(Dialogic.VAR.get_variable(MITRO_DEFEATED, false))
	$Actors/Decoration/Gilang.visible = not defeated
	$Actors/Decoration/Gilang.self_modulate = (
		Color.WHITE if Dialogic.VAR.get_variable(REVEALED, false) else Color("#231e2c")
	)
	$Actors/Decoration/Jade.visible = defeated and not Dialogic.VAR.get_variable(JADE_COLLECTED, false)
	$ArenaEntrance.destination_path = "" if defeated else "res://scenes/locations/chasm_mitro_arena.tscn"
