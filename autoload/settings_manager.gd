extends Node

signal language_changed(locale: String)

const SETTINGS_PATH := "user://settings.cfg"
const SUPPORTED_LANGUAGES := ["en", "id"]

var current_language: String = "en"

var volume_levels: Dictionary = {
	"Master": 1.0,
	"BGM": 0.8,
	"SFX": 0.8
}

var display_index: int = 0
var window_mode: String = "fullscreen"
var resolution: Vector2i = Vector2i(1280, 720)
var vsync_enabled: bool = true

var _config: ConfigFile = ConfigFile.new()
var _save_timer: Timer

func _ready() -> void:
	# Debounce disk writes while dragging sliders.
	_save_timer = Timer.new()
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.5
	add_child(_save_timer)
	_save_timer.timeout.connect(_save_settings)

	# Load existing settings.
	_config.load(SETTINGS_PATH)

	var saved_language := str(_config.get_value("general", "language", "en"))

	if saved_language in SUPPORTED_LANGUAGES:
		current_language = saved_language

	TranslationServer.set_locale(current_language)

	# Audio
	for bus_name in volume_levels:
		var default_value: float = volume_levels[bus_name]

		var saved_value := float(_config.get_value("audio", str(bus_name).to_lower(), default_value))

		volume_levels[bus_name] = clampf(saved_value, 0.0, 1.0)

		_apply_bus_volume(str(bus_name), volume_levels[bus_name])

	# Video
	window_mode = str(_config.get_value("video", "window_mode", "fullscreen"))

	if window_mode not in ["windowed", "fullscreen"]:
		window_mode = "fullscreen"

	resolution = Vector2i(
		int(_config.get_value("video", "width", 1280)),
		int(_config.get_value("video", "height", 720)),
	)

	vsync_enabled = bool(_config.get_value("video", "vsync", true))

	display_index = int(_config.get_value("video", "display_index", DisplayServer.get_primary_screen()))
	_apply_display()

# =================================================
# LANGUAGE
# =================================================

func set_language(language: String) -> void:
	if language not in SUPPORTED_LANGUAGES:
		return

	if current_language == language:
		return

	current_language = language
	TranslationServer.set_locale(language)

	_config.set_value("general", "language", language)
	_queue_save()

	language_changed.emit(language)

# =================================================
# AUDIO
# =================================================

func get_volume(bus_name: String) -> float:
	return float(volume_levels.get(bus_name, 1.0))

func set_volume(bus_name: String, value: float) -> void:
	if not volume_levels.has(bus_name):
		return

	var volume := clampf(value, 0.0, 1.0)

	volume_levels[bus_name] = volume
	_apply_bus_volume(bus_name, volume)

	_config.set_value("audio", bus_name.to_lower(), volume)

	_queue_save()

func _apply_bus_volume(bus_name: String, volume: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return

	AudioServer.set_bus_volume_linear(bus_index, volume)

# =================================================
# AUDIO
# =================================================

func set_window_mode(mode: String) -> void:
	if mode not in ["windowed", "fullscreen"]:
		return

	window_mode = mode
	_apply_video()

	_config.set_value("video", "window_mode", mode)
	_queue_save()

func set_resolution(size: Vector2i) -> void:
	resolution = size

	_config.set_value("video", "width", size.x)
	_config.set_value("video", "height", size.y)

	if window_mode == "windowed":
		_apply_video()

	_queue_save()

func set_vsync(enabled: bool) -> void:
	vsync_enabled = enabled

	_config.set_value("video", "vsync", enabled)
	_apply_video()

	_queue_save()

func _apply_video() -> void:
	# Mobile and web platforms manage window size differently
	if OS.has_feature("mobile") or OS.has_feature("web"):
		return

	if window_mode == "fullscreen":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

		DisplayServer.window_set_size(resolution)

	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED)

func set_display(index: int) -> void:
	if index < 0 or index >= DisplayServer.get_screen_count():
		return

	display_index = index
	_apply_display()

	_config.set_value("video", "display_index", display_index)
	_queue_save()

func _apply_display() -> void:
	if OS.has_feature("mobile") or OS.has_feature("web"):
		return

	var screen_count := DisplayServer.get_screen_count()

	if screen_count <= 0:
		return

	if display_index < 0 or display_index >= screen_count:
		display_index = clampi(DisplayServer.get_primary_screen(), 0, screen_count - 1)

	if DisplayServer.window_get_current_screen() != display_index:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_current_screen(display_index)

	_apply_video()

	if window_mode == "windowed":
		var usable_rect := DisplayServer.screen_get_usable_rect(display_index)
		var window_size := DisplayServer.window_get_size()

		DisplayServer.window_set_position(usable_rect.position + (usable_rect.size - window_size) / 2)

# =================================================
# SAVE SETTINGS
# =================================================

func _queue_save() -> void:
	_save_timer.start()

func _save_settings() -> void:
	var error := _config.save(SETTINGS_PATH)

	if error != OK:
		push_error("Failed to save settings.")

func _exit_tree() -> void:
	if _save_timer != null and not _save_timer.is_stopped():
		_save_settings()
