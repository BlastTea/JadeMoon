extends CanvasLayer

@export var inside_library := false
@export var inside_chasm := false
@export var inside_harbor := false
@onready var objective: Label = $Panel/Objective
@onready var panel: PanelContainer = $Panel


func _ready() -> void:
	if inside_harbor:
		panel.set_anchor_and_offset(SIDE_LEFT, 0.5, 16.0)
		panel.set_anchor_and_offset(SIDE_RIGHT, 1.0, -16.0)
		panel.offset_top = 16.0
		panel.offset_bottom = 42.0
		objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	if inside_harbor:
		if not Dialogic.VAR.get_variable("Story.festival_intro_seen", false):
			return "Jelajahi pelabuhan dan temui Yin Hua."
		if not Dialogic.VAR.get_variable("Story.asked_levant_directions", false):
			return "Bicara dengan Yin Hua tentang perjalanan ke Levant."
		if not Dialogic.VAR.get_variable("Story.rested_at_harbor_inn", false):
			return "Istirahat di penginapan sebelum berlayar."
		return "Ke dermaga, lalu tekan E untuk berlayar ke Levant."

	if inside_chasm:
		if Dialogic.VAR.get_variable("Story.chasm_jade_polished", false):
			return "Keluar lewat pintu masuk Chasm dan bawa giok ke Yixiao."
		if Dialogic.VAR.get_variable("Story.chasm_jade_collected", false):
			return "Turun lewat gerbang besar dan poles giok di meja dekat pintu masuk."
		if Dialogic.VAR.get_variable("Story.chasm_mitro_defeated", false):
			return "Ambil giok yang tertinggal di lorong atas."
		if Dialogic.VAR.get_variable("Story.gilang_revealed", false):
			return "Masuk ke arena lewat gerbang besar."
		return "Temui penjaga Toko Nusantara 25 Jam."
	if Dialogic.VAR.get_variable("Story.chasm_jade_collected", false):
		if not Dialogic.VAR.get_variable("Story.chasm_jade_polished", false):
			return "Kembali ke Chasm dan poles giok di meja dekat pintu masuk."
		return "Serahkan giok ke Yixiao di ruang baca." if inside_library else "Bawa giok ke perpustakaan Akademiya."

	var has_jade_request: bool = Dialogic.VAR.get_variable("Story.accepted_chasm_jade_request", false)
	var heard_warning: bool = Dialogic.VAR.get_variable("Story.heard_chasm_warning", false)
	var met_merchant: bool = Dialogic.VAR.get_variable("Story.met_nusantara_merchant", false)
	if inside_library:
		if has_jade_request:
			if heard_warning:
				return "Keluar dari perpustakaan, lalu masuk ke Chasm lewat jalur timur."
			if not met_merchant:
				return "Keluar dari perpustakaan dan temui penjaga Toko Nusantara 25 Jam di bazar."
			return "Keluar dari perpustakaan dan temui penjaga tambang di timur pasar."
		if Dialogic.VAR.get_variable("Story.met_zephyr_at_library", false):
			return "Temui Yixiao di ruang baca sebelah kiri."
		return "Bicara dengan Zephyr di dekat meja katalog."

	if heard_warning:
		return "Masuk ke Chasm lewat jalur timur."
	if not met_merchant:
		return "Temui penjaga Toko Nusantara 25 Jam di bazar."
	if not has_jade_request:
		return "Cari Yixiao di perpustakaan Akademiya."
	return "Bicara dengan penjaga tambang di timur pasar."
