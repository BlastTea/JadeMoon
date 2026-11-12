extends Node2D

func _ready() -> void:
	call_deferred("_test_dialogue")

func _test_dialogue() -> void:
	DialogueManager.start_dialogue("res://data/dialogue/act_01/festival_intro.json")
