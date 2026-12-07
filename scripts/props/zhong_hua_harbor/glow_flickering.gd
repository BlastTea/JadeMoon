extends Sprite2D

@export var glow_alpha_min: float = 0.22
@export var glow_alpha_max: float = 0.42

@export var glow_scale_min: float = 1.15
@export var glow_scale_max: float = 1.32

var flicker_phase: float
var start_x: float

func _ready() -> void:
	flicker_phase = randf() * TAU
	start_x = global_position.x

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0

	var flicker_a := sin(t * 7.0 + flicker_phase)
	var flicker_b := sin(t * 11.0 + flicker_phase * 1.37)
	var flicker := float(clamp((flicker_a * 0.65 + flicker_b * 0.35 + 1.0) * 0.5, 0.0, 1.0))

	var glow_alpha := float(lerp(glow_alpha_min, glow_alpha_max, flicker))
	var glow_scale := float(lerp(glow_scale_min, glow_scale_max, flicker))

	modulate.a = glow_alpha
	scale = Vector2.ONE * glow_scale
