extends Node

const PORTRAITS: Dictionary = {
	"aluca": {
		"neutral": preload("res://assets/characters/aluca/portraits/neutral.png"),
	},
	"luna": {
		"neutral": preload("res://assets/characters/luna/portraits/neutral.png"),
	},
	"yin hua": {
		"neutral": preload("res://assets/characters/yin_hua/portraits/neutral.png"),
	},
	"yixiao": {
		"neutral": preload("res://assets/characters/yixiao/portraits/neutral.png"),
	},
	"zenith": {
		"neutral": preload("res://assets/characters/zenith/portraits/neutral.png"),
	},
	"zephyr": {
		"neutral": preload("res://assets/characters/zephyr/portraits/neutral.png"),
	},
}

signal dialogue_started
signal dialogue_ended

var is_active: bool = false
var current_id: String = ""

var story_nodes: Dictionary = {}
var flags: Dictionary = {}

var dialogue_box: DialogueBox

func _ready() -> void:
	SettingsManager.language_changed.connect(_on_language_changed)

func _on_language_changed(_locale: String) -> void:
	if not is_active:
		return

	if not is_instance_valid(dialogue_box):
		return

	_show_node(current_id)

func register_ui(box: DialogueBox) -> void:
	dialogue_box = box

	if not dialogue_box.next_requested.is_connected(_on_next_requested):
		dialogue_box.next_requested.connect(_on_next_requested)

	if not dialogue_box.choice_selected.is_connected(_on_choice_selected):
		dialogue_box.choice_selected.connect(_on_choice_selected)

func start_dialogue(path: String) -> void:
	if is_active:
		return

	if not is_instance_valid(dialogue_box):
		push_error("Dialogue UI is not registered.")
		return

	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("Cannot open dialogue: " + path)
		return

	var data: Variant = JSON.parse_string(file.get_as_text())

	if not data is Dictionary:
		push_error("Invalid dialogue JSON: " + path)
		return

	var nodes: Variant = data.get("nodes", {})

	if not nodes is Dictionary:
		push_error("Dialogue nodes must be a Dictionary.")
		return

	var start_id := str(data.get("start", ""))

	if not nodes.has(start_id):
		push_error("Dialogue start node not found.")
		return

	story_nodes = nodes
	is_active = true

	dialogue_started.emit()
	_show_node(start_id)

func get_portrait(character: String, expression: String = "neutral") -> Texture2D:
	var character_id := character.to_lower()

	if not PORTRAITS.has(character_id):
		return null

	var character_portraits: Dictionary = PORTRAITS[character_id]

	if character_portraits.has(expression):
		return character_portraits[expression]

	return character_portraits.get("neutral", null)

func _show_node(id: String) -> void:
	if id.is_empty():
		end_dialogue()
		return

	if not story_nodes.has(id):
		push_error("Dialogue node not found: " + id)
		end_dialogue()
		return

	current_id = id

	var node_data: Dictionary = story_nodes[id]
	var choices: Array = node_data.get("choices", [])

	var speaker = str(node_data.get("speaker", ""))
	var expression := str(node_data.get("expression", "neutral"))

	var dialogue_text := str(node_data.get("text", ""))

	# Translate text if a translation key exists
	if node_data.has("text_key"):
		dialogue_text = tr(str(node_data["text_key"]))

	var portrait := get_portrait(speaker, expression)

	dialogue_box.show_line(
		speaker,
		dialogue_text,
		choices,
		portrait,
	)

	#choice_menu.hide()
	#
	#if not choices.is_empty():
		#choice_menu.show_choices(choices)

func _on_next_requested() -> void:
	if not is_active:
		return

	var node_data: Dictionary = story_nodes[current_id]

	var next_id := str(node_data.get("next", ""))

	_show_node(next_id)

func _on_choice_selected(choice: Dictionary) -> void:
	if not is_active:
		return

	if choice.has("set_flag"):
		var flag_name := str(choice["set_flag"])
		flags[flag_name] = true

	var next_id := str(choice.get("next", ""))

	_show_node(next_id)

func end_dialogue() -> void:
	if not is_active:
		return

	is_active = false
	current_id = ""

	dialogue_box.hide()

	dialogue_ended.emit()
