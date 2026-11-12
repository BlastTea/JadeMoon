extends CharacterBody2D

@export var move_speed: float = 100.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing_direction: Vector2 = Vector2.DOWN

func _physics_process(_delta: float) -> void:
	if DialogueManager.is_active:
		velocity = Vector2.ZERO
		_update_animation("idle")
		return

	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	velocity = input_direction * move_speed

	if input_direction != Vector2.ZERO:
		facing_direction = input_direction
		_update_animation("walk")
	else:
		_update_animation("idle")

	move_and_slide()

func _update_animation(state: String) -> void:
	var direction_name := _get_direction_name(facing_direction)
	var animation_name := "%s_%s" % [state, direction_name]

	if sprite.animation != animation_name:
		sprite.play(animation_name)

func _get_direction_name(direction: Vector2) -> String:
	var angle := rad_to_deg(direction.angle())

	if angle < 0.0:
		angle += 360.0

	if angle >= 337.5 or angle < 22.5:
		return "e"
	elif angle < 67.5:
		return "se"
	elif angle < 112.5:
		return "s"
	elif angle < 157.5:
		return "sw"
	elif angle < 202.5:
		return "w"
	elif angle < 247.5:
		return "nw"
	elif angle < 292.5:
		return "n"
	else:
		return "ne"
