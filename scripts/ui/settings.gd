extends Control

signal back_requested

const RESOLUTIONS = [
	Vector2i(960, 540),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]

@onready var title_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var tabs: TabContainer = $PanelContainer/MarginContainer/VBoxContainer/TabContainer
@onready var back_button: Button = $PanelContainer/MarginContainer/VBoxContainer/BackButton

# Audio
@onready var master_slider: HSlider = tabs.get_node("AudioPage/VBoxContainer/MasterSlider")
@onready var bgm_slider: HSlider = tabs.get_node("AudioPage/VBoxContainer/BGMSlider")
@onready var sfx_slider: HSlider = tabs.get_node("AudioPage/VBoxContainer/SFXSlider")

# Video
@onready var display_option: OptionButton = tabs.get_node("VideoPage/VBoxContainer/DisplayOption")
@onready var display_mode_option: OptionButton = tabs.get_node("VideoPage/VBoxContainer/DisplayModeOption")
@onready var resolution_option: OptionButton = tabs.get_node("VideoPage/VBoxContainer/ResolutionOption")
@onready var vsync_check: CheckBox = tabs.get_node("VideoPage/VBoxContainer/VSyncCheck")

# Language
@onready var language_option: OptionButton = tabs.get_node("LanguagePage/VBoxContainer/LanguageOption")

func _ready() -> void:
	_setup_audio()
	_setup_video()
	_setup_language()

	back_button.pressed.connect(func(): back_requested.emit())

	SettingsManager.language_changed.connect(_on_language_changed)

	_update_translations()

# =================================================
# AUDIO
# =================================================

func _setup_audio() -> void:
	var sliders := {
		"Master": master_slider,
		"BGM": bgm_slider,
		"SFX": sfx_slider
	}

	for bus_name in sliders:
		var slider: HSlider = sliders[bus_name]

		slider.min_value = 0.0
		slider.max_value = 100.0
		slider.step = 1.0

		slider.set_value_no_signal(SettingsManager.get_volume(bus_name) * 100.0)

	master_slider.value_changed.connect(_on_master_volume_changed)

	bgm_slider.value_changed.connect(_on_bgm_volume_changed)

	sfx_slider.value_changed.connect(_on_sfx_volume_changed)

func _on_master_volume_changed(value: float) -> void:
	SettingsManager.set_volume("Master", value / 100.0)

func _on_bgm_volume_changed(value: float) -> void:
	SettingsManager.set_volume("BGM", value / 100.0)

func _on_sfx_volume_changed(value: float) -> void:
	SettingsManager.set_volume("SFX", value / 100.0)

# =================================================
# VIDEO
# =================================================

func _setup_video():
	display_mode_option.clear()

	display_mode_option.add_item("Windowed")
	display_mode_option.add_item("Fullscreen")

	display_mode_option.set_item_metadata(0, "windowed")
	display_mode_option.set_item_metadata(1, "fullscreen")

	display_mode_option.select(1 if SettingsManager.window_mode == "fullscreen" else 0)

	resolution_option.clear()

	for size in RESOLUTIONS:
		var label := "%d x %d" % [size.x, size.y]

		resolution_option.add_item(label)

		var index := resolution_option.item_count - 1
		resolution_option.set_item_metadata(index, size)

		if size == SettingsManager.resolution:
			resolution_option.select(index)

	resolution_option.disabled = SettingsManager.window_mode == "fullscreen"

	vsync_check.button_pressed = SettingsManager.vsync_enabled

	# Desktop-only video options
	if OS.has_feature("mobile") or OS.has_feature("web"):
		display_mode_option.disabled = true
		resolution_option.disabled = true
		vsync_check.disabled = true

	display_mode_option.item_selected.connect(_on_display_mode_selected)

	resolution_option.item_selected.connect(_on_resolution_selected)

	vsync_check.toggled.connect(_on_vsync_toggled)

	_refresh_display_options()
	display_option.item_selected.connect(_on_display_selected)

func _refresh_display_options() -> void:
	display_option.clear()

	var screen_count := DisplayServer.get_screen_count()

	for screen_index in range(screen_count):
		var screen_size := DisplayServer.screen_get_size(screen_index)

		var label := "%s (%d x %d)" % [
			tr("UI_SCREEN") % (screen_index + 1),
			screen_size.x,
			screen_size.y
		]

		display_option.add_item(label, screen_index)

	display_option.disabled = (screen_count <= 1 or OS.has_feature("mobile") or OS.has_feature("web"))

	if screen_count > 0:
		display_option.select(clampi(SettingsManager.display_index, 0, screen_count - 1))

func _on_display_selected(index: int) -> void:
	SettingsManager.set_display(display_option.get_item_id(index))

func _on_display_mode_selected(index: int) -> void:
	var mode := str(display_mode_option.get_item_metadata(index))

	SettingsManager.set_window_mode(mode)

	resolution_option.disabled = mode == "fullscreen"

func _on_resolution_selected(index: int) -> void:
	var size: Vector2i = resolution_option.get_item_metadata(index)

	SettingsManager.set_resolution(size)

func _on_vsync_toggled(enabled: bool) -> void:
	SettingsManager.set_vsync(enabled)

# =================================================
# LANGUAGE
# =================================================

func _setup_language() -> void:
	language_option.clear()

	language_option.add_item("English")
	language_option.add_item("Bahasa Indonesia")

	language_option.set_item_metadata(0, "en")
	language_option.set_item_metadata(1, "id")

	_sync_language_selection()

	language_option.item_selected.connect(_on_language_selected)


func _on_language_selected(index: int) -> void:
	var language := str(language_option.get_item_metadata(index))
	SettingsManager.set_language(language)

func _on_language_changed(_locale: String) -> void:
	_sync_language_selection()
	_update_translations()

func _sync_language_selection() -> void:
	for i in range(language_option.item_count):
		var locale := str(language_option.get_item_metadata(i))

		if locale == SettingsManager.current_language:
			language_option.select(i)
			break

# =================================================
# TRANSLATIONS
# =================================================

func _update_translations() -> void:
	title_label.text = tr("UI_SETTINGS")
	back_button.text = tr("UI_BACK")

	# Tab titles
	tabs.set_tab_title(0, tr("UI_AUDIO"))
	tabs.set_tab_title(1, tr("UI_VIDEO"))
	tabs.set_tab_title(2, tr("UI_LANGUAGE"))

	# Audio Labels
	var audio_page := tabs.get_node("AudioPage/VBoxContainer")

	audio_page.get_node("MasterLabel").text = tr("UI_MASTER_VOLUME")
	audio_page.get_node("BGMLabel").text = tr("UI_BGM_VOLUME")
	audio_page.get_node("SFXLabel").text = tr("UI_SFX_VOLUME")

	# Video Labels
	var video_page := tabs.get_node("VideoPage/VBoxContainer")
	video_page.get_node("DisplayLabel").text = tr("UI_DISPLAY")
	_refresh_display_options()

	video_page.get_node("DisplayModeLabel").text = tr("UI_DISPLAY_MODE")
	video_page.get_node("ResolutionLabel").text = tr("UI_RESOLUTION")

	vsync_check.text = tr("UI_VSYNC")

	display_mode_option.set_item_text(0, tr("UI_WINDOWED"))
	display_mode_option.set_item_text(1, tr("UI_FULLSCREEN"))

	# Language Label
	tabs.get_node("LanguagePage/VBoxContainer/LanguageLabel").text = tr("UI_LANGUAGE")
