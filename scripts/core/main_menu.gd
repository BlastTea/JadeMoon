extends Control

# NB: The main.tscn could be temporary, the scene is just a test
# TODO: maybe remove main.tscn in the future?
const GAME_SCENE: String = "res://scenes/core/main.tscn"

@onready var menu_container: CenterContainer = $CenterContainer

@onready var continue_button: Button = $CenterContainer/VBoxContainer/ContinueButton
@onready var new_game_button: Button = $CenterContainer/VBoxContainer/NewGameButton
@onready var settings_button: Button = $CenterContainer/VBoxContainer/SettingsButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

@onready var settings_screen: Control = $SettingsScreen

func _ready() -> void:
	settings_screen.hide()

	new_game_button.pressed.connect(_on_new_game_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	settings_screen.connect("back_requested", _on_settings_back_requested)

	SettingsManager.language_changed.connect(_update_translations)

	continue_button.disabled = true

	_update_translations(SettingsManager.current_language)

	new_game_button.grab_focus()

func _on_new_game_pressed() -> void:
	# Reset all Dialogic variables to their default values
	Dialogic.VAR.reset()

	var error := get_tree().change_scene_to_file(GAME_SCENE)

	if error != OK:
		push_error("Failed to load game scene: %s" % error)

func _on_settings_pressed() -> void:
	menu_container.hide()
	settings_screen.show()

func _on_settings_back_requested() -> void:
	settings_screen.hide()
	menu_container.show()

	settings_button.grab_focus()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _update_translations(_locale: String) -> void:
	continue_button.text = tr("UI_CONTINUE_GAME")
	new_game_button.text = tr("UI_NEW_GAME")
	settings_button.text = tr("UI_SETTINGS")
	quit_button.text = tr("UI_QUIT")
