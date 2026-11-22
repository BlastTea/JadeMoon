@tool
extends DialogicLayoutLayer

@export_range(0.0, 1.0, 0.05)
var inactive_opacity: float = 0.4

var active_speaker: DialogicCharacter = null

## A layer that allows showing 5 portraits, like in a visual novel.

## The canvas layer that the portraits are on.
@export var portrait_size_mode: DialogicNode_PortraitContainer.SizeModes = DialogicNode_PortraitContainer.SizeModes.FIT_SCALE_HEIGHT

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	Dialogic.Text.speaker_updated.connect(_on_speaker_updated)

	Dialogic.Portraits.character_joined.connect(_on_character_joined)

func _on_speaker_updated(speaker: DialogicCharacter) -> void:
	active_speaker = speaker
	_update_portrait_opacity()

func _on_character_joined(_info: Dictionary) -> void:
	call_deferred("_update_portrait_opacity")

func _update_portrait_opacity() -> void:
	for character in Dialogic.Portraits.get_joined_characters():
		var portrait: DialogicPortrait = Dialogic.Portraits.get_character_portrait(character)

		if not is_instance_valid(portrait):
			continue

		if character == active_speaker:
			portrait.modulate = Color.WHITE
		else:
			portrait.modulate = Color(0.55, 0.55, 0.55, 0.0)

func _apply_export_overrides() -> void:
	# apply portrait size
	for child: DialogicNode_PortraitContainer in %Portraits.get_children():
		child.size_mode = portrait_size_mode
		child.update_portrait_transforms()
