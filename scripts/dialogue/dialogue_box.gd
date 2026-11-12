class_name DialogueBox
extends CanvasLayer

signal next_requested
signal choice_selected(choice: Dictionary)

@export_group("Typewriter Settings")

@export_range(1.0, 120.0, 1.0)
var characters_per_second: float = 35.0

@export_group("Punctuation Delay")

@export_range(0.0, 1.0, 0.01)
var comma_delay: float = 0.12

@export_range(0.0, 1.0, 0.01)
var period_delay: float = 0.30

@export_range(0.0, 1.0, 0.01)
var question_delay: float = 0.35

@export_range(0.0, 1.0, 0.01)
var exclamation_delay: float = 0.25

@export_range(0.0, 1.0, 0.01)
var colon_delay: float = 0.18

@onready var name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var dialogue_text: RichTextLabel = $PanelContainer/MarginContainer/VBoxContainer/DialogueText
@onready var next_button: Button = $PanelContainer/MarginContainer/VBoxContainer/NextButton
@onready var choices_container: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/ChoicesContainer
@onready var character_portraits: TextureRect = $CharacterPortraits
@onready var typing_sound: AudioStreamPlayer = $TypingSound

var is_typing = false
var total_characters: int = 0
var visible_count: int = 0
var time_until_next_character: float = 0.0
var parsed_text: String = ""

var pending_choices: Array = []

func _ready() -> void:
	DialogueManager.register_ui(self)

	next_button.pressed.connect(_on_next_pressed)

	choices_container.hide()
	hide()

func _process(delta: float) -> void:
	if not is_typing:
		return

	time_until_next_character -= delta

	while time_until_next_character <= 0.0 and is_typing:
		visible_count += 1

		dialogue_text.visible_characters = visible_count

		if visible_count >= total_characters:
			finish_typing()
			break

		var current_character := parsed_text.substr(visible_count - 1, 1)

		if visible_count % 2 == 0:
			if current_character not in [" ", "\n", ".", ",", "!", "?", ":", ";", "..."]:
				typing_sound.pitch_scale = randf_range(0.94, 1.06)
				typing_sound.play()

		var delay := 1.0 / characters_per_second
		delay += _get_punctuation_delay(current_character)

		time_until_next_character += delay

func _get_punctuation_delay(character: String) -> float:
	match character:
		",":
			return comma_delay
		".":
			# Avoid multiple pauses in "..."
			if visible_count < total_characters:
				var next_char := parsed_text.substr(visible_count, 1)

				if next_char == ".":
					return 0.0

			return period_delay
		"?":
			return question_delay
		"!":
			return exclamation_delay
		":", ";":
			return colon_delay
		"...":
			return 0.45
		_:
			return 0.0

func show_line(speaker: String, text: String, choices: Array, portrait: Texture2D = null) -> void:
	name_label.text = speaker

	# Set the full text, but initially hide all characters
	dialogue_text.text = text
	dialogue_text.visible_characters = 0

	# Reset typewriter state
	parsed_text = dialogue_text.get_parsed_text()
	total_characters = dialogue_text.get_total_character_count()

	visible_count = 0
	time_until_next_character = 0.0
	is_typing = total_characters > 0

	# Store choices until the text is fully revealed
	pending_choices = choices.duplicate(true)

	# Update character portrait
	character_portraits.texture = portrait
	character_portraits.visible = portrait != null

	# Reset choices
	clear_choices_buttons()
	choices_container.hide()

	# Show skip button while typing
	next_button.text = tr("UI_SKIP")
	next_button.show()

	show()

	if not is_typing:
		finish_typing()

func finish_typing() -> void:
	is_typing = false

	# Reveal all remaining characters
	dialogue_text.visible_characters = -1

	next_button.text = tr("UI_CONTINUE")

	# Show choices only after typing finishes
	if not pending_choices.is_empty():
		next_button.hide()
		show_choices(pending_choices)
	else:
		next_button.show()

func clear_choices_buttons() -> void:
	# Remove previous buttons
	for child in choices_container.get_children():
		choices_container.remove_child(child)
		child.queue_free()

func show_choices(options: Array) -> void:
	clear_choices_buttons()

	# Generate buttons from dialogue options
	for option in options:
		if not option is Dictionary:
			continue

		var button := Button.new()
		var text_key := str(option.get("text_key", option.get("text", "Continue")))

		button.text = tr(text_key)

		button.pressed.connect(_on_choice_pressed.bind(option))

		choices_container.add_child(button)

	choices_container.show()

	# Keyboard/controller accessibility
	if choices_container.get_child_count() > 0:
		var first_button := choices_container.get_child(0) as Button
		first_button.grab_focus()

func _on_next_pressed() -> void:
	if is_typing:
		finish_typing()
		return

	next_requested.emit()

func _on_choice_pressed(choice: Dictionary) -> void:
	choices_container.hide()
	clear_choices_buttons()

	choice_selected.emit(choice)
