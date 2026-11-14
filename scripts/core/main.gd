extends Node2D

func _ready() -> void:
	Dialogic.timeline_started.connect(_on_dialogue_started)
	Dialogic.timeline_ended.connect(_on_dialogue_ended)

	# Start the opening dialogue after scene initialization
	call_deferred("_start_intro")

func _start_intro() -> void:
	if Dialogic.current_timeline != null:
		return

	Dialogic.start("festival_intro")

func _on_dialogue_started() -> void:
	print("Dialogue started")

func _on_dialogue_ended() -> void:
	print("Dialogue ended")
	get_tree().change_scene_to_file("res://scenes/core/main_menu.tscn")
	# TODO: go to another scene or something
