extends Button


func _ready() -> void:
	pressed.connect(_toggle_skip)
	Dialogic.timeline_ended.connect(_stop_skipping)
	Dialogic.Inputs.auto_skip.toggled.connect(_update_label)


func _process(_delta: float) -> void:
	var waiting_for_choice := Dialogic.current_state == Dialogic.States.AWAITING_CHOICE
	visible = Dialogic.current_timeline != null and not Dialogic.paused and not waiting_for_choice
	if waiting_for_choice and Dialogic.Inputs.auto_skip.enabled:
		_stop_skipping()


func _toggle_skip() -> void:
	if not visible:
		return
	var auto_skip: DialogicAutoSkip = Dialogic.Inputs.auto_skip
	auto_skip.enabled = not auto_skip.enabled


func _stop_skipping() -> void:
	Dialogic.Inputs.auto_skip.enabled = false


func _update_label(skipping: bool) -> void:
	text = "DIALOGUE_STOP_SKIP_SHORTCUT" if skipping else "DIALOGUE_SKIP_SHORTCUT"
