class_name DialogueBox
extends CanvasLayer

signal next_requested
signal choice_selected(choice: Dictionary)

@onready var name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var dialogue_text: RichTextLabel = $PanelContainer/MarginContainer/VBoxContainer/DialogueText
@onready var next_button: Button = $PanelContainer/MarginContainer/VBoxContainer/NextButton
@onready var choices_container: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/ChoicesContainer
@onready var character_portraits: TextureRect = $CharacterPortraits

func _ready() -> void:
	DialogueManager.register_ui(self)
	next_button.pressed.connect(_on_next_pressed)
	hide()

func show_line(speaker: String, text: String, choices: Array, portrait: Texture2D = null) -> void:
	name_label.text = speaker
	dialogue_text.text = text

	clear_choices_buttons()
	choices_container.visible = not choices.is_empty()
	next_button.visible = choices.is_empty()

	character_portraits.texture = portrait
	character_portraits.visible = portrait != null

	if not choices.is_empty():
		show_choices(choices)

	show()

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

	# Keyboard/controller accessibility
	if choices_container.get_child_count() > 0:
		var first_button := choices_container.get_child(0) as Button
		first_button.grab_focus()

func _on_next_pressed() -> void:
	next_requested.emit()

func _on_choice_pressed(choice: Dictionary) -> void:
	choice_selected.emit(choice)
	clear_choices_buttons()
