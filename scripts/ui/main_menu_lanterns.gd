extends Control

@export var lantern_texture: Texture2D

@export_range(1.0, 15.0, 0.5)
var spawn_interval: float = 5.0

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rng.randomize()

	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true

	add_child(timer)
	timer.timeout.connect(_spawn_lantern)

	_spawn_lantern()

func _spawn_lantern() -> void:
	if lantern_texture == null:
		return

	var lantern := TextureRect.new()

	lantern.texture = lantern_texture
	lantern.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lantern.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lantern.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Random Lantern Size

	var height := rng.randf_range(28.0, 52.0)

	var aspect := (float(lantern_texture.get_width()) / (float(lantern_texture.get_height())))

	lantern.size = Vector2(height * aspect, height)

	# Start near the houses
	var start_position := Vector2(size.x * rng.randf_range(0.65, 0.92), size.y * rng.randf_range(0.65, 0.82))

	lantern.position = start_position
	add_child(lantern)

	# Floating animation
	var duration := rng.randf_range(12.0, 20.0)

	var end_position := start_position + Vector2(
		rng.randf_range(-90.0, 30.0),
		-size.y * rng.randf_range(0.45, 0.75)
	)

	var tween := create_tween()

	tween.tween_property(
		lantern,
		"position",
		end_position,
		duration
	).set_trans(Tween.TRANS_SINE)

	# Fade out near the end of the flight
	tween.parallel().tween_property(
		lantern,
		"modulate:a",
		0.0,
		duration * 0.35
	).set_delay(duration * 0.65)

	tween.tween_callback(lantern.queue_free)
