extends Node

signal language_changed(locale: String)

const SETTINGS_PATH := "user://settings.cfg"
const SUPPORTED_LANGUAGES := ["en", "id"]

var current_language: String = "en"

func _ready() -> void:
	var config := ConfigFile.new()

	var language := "en"

	if config.load(SETTINGS_PATH) == OK:
		language = str(config.get_value("general", "language", "en"))

	_apply_language(language)

func set_language(language: String) -> void:
	if language not in SUPPORTED_LANGUAGES:
		push_warning("Unsupported language: " + language)
		return

	if current_language == language:
		return

	_apply_language(language)

	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)

	config.set_value("general", "language", language)

	var error := config.save(SETTINGS_PATH)

	if error != OK:
		push_error("Failed to save language settings.")

func _apply_language(language: String) -> void:
	if language not in SUPPORTED_LANGUAGES:
		language = "en"

	current_language = language

	TranslationServer.set_locale(language)

	language_changed.emit(language)
