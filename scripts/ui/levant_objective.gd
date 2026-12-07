extends CanvasLayer

@export var inside_library := false
@onready var objective: Label = $Panel/Objective


func _ready() -> void:
	Dialogic.VAR.variable_changed.connect(_on_story_changed)
	Dialogic.timeline_started.connect(_refresh)
	Dialogic.timeline_ended.connect(_refresh)
	_refresh()


func _on_story_changed(_change: Dictionary) -> void:
	_refresh()


func _refresh() -> void:
	objective.text = _current_objective()
	visible = Dialogic.current_timeline == null and not objective.text.is_empty()


func _current_objective() -> String:
	if Dialogic.VAR.get_variable("Story.chasm_jade_collected", false):
		return ""

	var has_jade_request: bool = Dialogic.VAR.get_variable("Story.accepted_chasm_jade_request", false)
	if inside_library:
		if has_jade_request:
			return "Kembali ke halaman Akademiya."
		if Dialogic.VAR.get_variable("Story.met_zephyr_at_library", false):
			return "Temui Yixiao di ruang baca sebelah kiri."
		return "Bicara dengan Zephyr di dekat meja katalog."

	if Dialogic.VAR.get_variable("Story.heard_chasm_warning", false):
		return "Masuk ke Chasm lewat jalur timur."
	if not Dialogic.VAR.get_variable("Story.met_nusantara_merchant", false):
		return "Temui penjaga Toko Nusantara 25 Jam di bazar."
	if not has_jade_request:
		return "Cari Yixiao di perpustakaan Akademiya."
	return "Bicara dengan penjaga tambang di timur pasar."
