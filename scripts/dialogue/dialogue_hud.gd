extends CanvasLayer

func _ready() -> void:
	DialogueManager.register_ui(
		$DialogueBox as DialogueBox,
	)
