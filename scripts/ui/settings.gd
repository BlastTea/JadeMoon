extends Control

signal back_requested

@onready var language_label: Label = $VBoxContainer/LanguageLabel
@onready var language_option: OptionButton = $VBoxContainer/LanguageOption
@onready var back_button: Button = $VBoxContainer/BackButton

func _ready() -> void:
	language_option.clear()

	language_option.add_item("English")
	language_option.add_item("Bahasa Indonesia")

	language_option.set_item_metadata(0, "en")
	language_option.set_item_metadata(1, "id")

	# Set currently selected language
	for i in range(language_option.item_count):
		var locale := str(language_option.get_item_metadata(i))

		if locale == SettingsManager.current_language:
			language_option.select(i)
			break

	language_option.item_selected.connect(_on_language_selected)

	back_button.pressed.connect(_on_back_pressed)

	SettingsManager.language_changed.connect(_on_language_changed)

	_update_translations()

func _on_language_selected(index: int) -> void:
	var language := str(language_option.get_item_metadata(index))
	SettingsManager.set_language(language)

func _on_language_changed(_locale: String) -> void:
	_update_translations()

func _update_translations() -> void:
	language_label.text = tr("UI_LANGUAGE")
	back_button.text = tr("UI_BACK")

func _on_back_pressed() -> void:
	back_requested.emit()
