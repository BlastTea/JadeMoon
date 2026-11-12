extends Control

@onready var language_option: OptionButton = $VBoxContainer/LanguageOption

func _ready() -> void:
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

func _on_language_selected(index: int) -> void:
	var language := str(language_option.get_item_metadata(index))
	SettingsManager.set_language(language)
