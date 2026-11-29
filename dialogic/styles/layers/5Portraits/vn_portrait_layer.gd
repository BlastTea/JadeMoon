@tool
extends DialogicLayoutLayer

@export_group("Talking Portrait")

@export var talk_portrait_name: String = "talk"

@export_group("Speaker Zoom")

@export_range(1.0, 1.5, 0.01)
var active_zoom: float = 1.12

@export_range(0.0, 1.0, 0.01)
var zoom_duration: float = 0.25

@export_group("Portrait Settings")

@export var portrait_size_mode: DialogicNode_PortraitContainer.SizeModes = DialogicNode_PortraitContainer.SizeModes.FIT_SCALE_HEIGHT

var active_speaker: DialogicCharacter = null

var talking_character: DialogicCharacter = null

var previous_portraits: Dictionary = {}

var base_scales: Dictionary = {}
var portrait_tweens: Dictionary = {}
var zoom_targets: Dictionary = {}
var zoom_holders: Dictionary = {}

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	Dialogic.Text.speaker_updated.connect(_on_speaker_updated)

	Dialogic.Text.text_started.connect(_on_text_started)

	Dialogic.Text.text_finished.connect(_on_text_finished)

	Dialogic.Portraits.character_joined.connect(_on_character_joined)
	Dialogic.Portraits.character_left.connect(_on_character_left)

func _on_speaker_updated(speaker: DialogicCharacter) -> void:
	# Restore the previous speaker if necessary.
	if talking_character != null:
		if talking_character != speaker:
			_restore_talking_portrait()

	active_speaker = speaker
	_update_portrait_zoom()

func _on_text_started(info: Dictionary) -> void:
	var character_value: Variant = info.get("character", null)

	if not (character_value is DialogicCharacter):
		return

	var character: DialogicCharacter = character_value as DialogicCharacter

	if character == null:
		_restore_talking_portrait()
		return

	_on_speaker_updated(character)

	# Restore the previous text's portrait if needed.
	if talking_character != null:
		_restore_talking_portrait()

	# Ignore characters that are not on screen.
	if not Dialogic.Portraits.is_character_joined(character):
		return

	# IMPORTANT:
	# If this character has no talk portrait
	# ignore the request and preserve its state.
	if not character.portraits.has(talk_portrait_name):
		return

	var portrait: DialogicPortrait = Dialogic.Portraits.get_character_portrait(character)

	if not is_instance_valid(portrait):
		return

	var current_portrait: String = portrait.portrait

	# Already using talk:
	# Do not overwrite or save its current state.
	if current_portrait == talk_portrait_name:
		return

	# Save the exact previous expression.
	previous_portraits[character] = current_portrait

	talking_character = character

	# Temporarily switch to talk.
	Dialogic.Portraits.change_character_portrait(
		character,
		talk_portrait_name,
		"Fade Cross",
		0.0
	)


func _on_text_finished(info: Dictionary) -> void:
	if not is_instance_valid(talking_character):
		return

	_restore_talking_portrait()

func _restore_talking_portrait() -> void:
	if talking_character == null:
		return

	var character := talking_character

	talking_character = null

	# Nothing was saved, so keep the current state.
	if not previous_portraits.has(character):
		return

	var previous_name: String = str(previous_portraits[character])

	# Clear saved state after retrieving it.
	previous_portraits.erase(character)

	if not is_instance_valid(character):
		return

	if not Dialogic.Portraits.is_character_joined(character):
		return

	var portrait: DialogicPortrait = Dialogic.Portraits.get_character_portrait(character)

	if not is_instance_valid(portrait):
		return

	# If another event already changed the portrait,
	# do not override that newer expression.
	if portrait.portrait != talk_portrait_name:
		return

	# Fall back to the default if needed.
	if previous_name.is_empty():
		previous_name = character.default_portrait

	if previous_name.is_empty():
		return

	if not character.portraits.has(previous_name):
		return

	# Restore the exact previous portrait.
	Dialogic.Portraits.change_character_portrait(
		character,
		previous_name,
		"Fade Cross",
		0.0,
	)


func _on_character_joined(_info: Dictionary) -> void:
	call_deferred("_update_portrait_zoom")

func _on_character_left(info: Dictionary) -> void:
	var character: DialogicCharacter = info.get("character") as DialogicCharacter

	if character == null:
		return

	_clear_zoom_state(character)

	previous_portraits.erase(character)

	if talking_character == character:
		talking_character = null

	if active_speaker == character:
		active_speaker = null

	call_deferred("_update_portrait_zoom")

func _update_portrait_zoom() -> void:
	for character in Dialogic.Portraits.get_joined_characters():
		var node: Node = Dialogic.Portraits.get_character_node(character)

		if not is_instance_valid(node):
			continue

		if not (node is Node2D):
			continue

		var holder: Node2D = node as Node2D

		if (not zoom_holders.has(character) or zoom_holders[character] != holder):
			if portrait_tweens.has(character):
				var old_tween: Tween = portrait_tweens[character]

				if old_tween.is_valid():
					old_tween.kill()

			zoom_holders[character] = holder
			base_scales[character] = holder.scale

			zoom_targets.erase(character)
			portrait_tweens.erase(character)

		var original_scale: Vector2 = base_scales[character]

		var target_scale: Vector2 = original_scale

		if character == active_speaker:
			target_scale = original_scale * active_zoom

		holder.modulate = Color.WHITE

		if zoom_targets.has(character):
			var previous_target: Vector2 = zoom_targets[character]

			if previous_target.is_equal_approx(target_scale):
				continue

		zoom_targets[character] = target_scale

		if portrait_tweens.has(character):
			var previous_tween: Tween = portrait_tweens[character]

			if previous_tween.is_valid():
				previous_tween.kill()

			portrait_tweens.erase(character)

		if zoom_duration <= 0.0:
			holder.scale = target_scale
			continue

		var tween: Tween = create_tween()

		tween.tween_property(
			holder,
			"scale",
			target_scale,
			zoom_duration
		).set_trans(
			Tween.TRANS_SINE
		).set_ease(
			Tween.EASE_OUT
		)

		portrait_tweens[character] = tween

func _clear_zoom_state(character: DialogicCharacter) -> void:
	if portrait_tweens.has(character):
		var tween: Tween = portrait_tweens[character]

		if tween.is_valid():
			tween.kill()

	portrait_tweens.erase(character)
	base_scales.erase(character)
	zoom_targets.erase(character)
	zoom_holders.erase(character)

func _apply_export_overrides() -> void:
	for child: DialogicNode_PortraitContainer in %Portraits.get_children():
		child.size_mode = portrait_size_mode
		child.update_portrait_transforms()
