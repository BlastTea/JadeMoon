class_name DialogueBox
extends CanvasLayer

signal next_requested
signal choice_selected(choice: Dictionary)

@export_range(1.0, 120.0, 1.0)
var characters_per_second: float = 35.0

@onready var name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var dialogue_text: RichTextLabel = $PanelContainer/MarginContainer/VBoxContainer/DialogueText
@onready var next_button: Button = $PanelContainer/MarginContainer/VBoxContainer/NextButton
@onready var choices_container: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/ChoicesContainer
@onready var character_portraits: TextureRect = $CharacterPortraits

var is_typing = false
var typing_progress: float = 0.0
var total_characters: int = 0
var pending_choices: Array = []

func _ready() -> void:
	DialogueManager.register_ui(self)

	next_button.pressed.connect(_on_next_pressed)

	choices_container.hide()
	hide()

func _process(delta: float) -> void:
	if not is_typing:
		return

	typing_progress += characters_per_second * delta

	var visible_count := mini(int(typing_progress), total_characters)

	dialogue_text.visible_characters = visible_count

	if visible_count >= total_characters:
		finish_typing()

func show_line(speaker: String, text: String, choices: Array, portrait: Texture2D = null) -> void:
	name_label.text = speaker

	# Set the full text, but initially hide all characters
	dialogue_text.text = text
	dialogue_text.visible_characters = 0

	# Reset typewriter state
	typing_progress = 0.0
	total_characters = dialogue_text.get_total_character_count()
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
	next_button.text = "Skip"
	next_button.show()

	show()

	if not is_typing:
		finish_typing()

func finish_typing() -> void:
	is_typing = false

	# Reveal all remaining characters
	dialogue_text.visible_characters = -1

	next_button.text = "Continue"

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
		button.text = str(option.get("text", "Continue"))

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
