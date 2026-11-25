extends Node2D

@onready var lantern_sprite: Sprite2D = $LanternSprite
@onready var glow: Sprite2D = $Glow

@export var min_rise_speed: float = 22.0
@export var max_rise_speed: float = 38.0

@export var sway_amount: float = 10.0
@export var sway_speed_min: float = 0.6
@export var sway_speed_max: float = 1.2

@export var glow_alpha_min: float = 0.22
@export var glow_alpha_max: float = 0.42

@export var glow_scale_min: float = 1.15
@export var glow_scale_max: float = 1.32

@export var sprite_brightness_min: float = 0.92
@export var sprite_brightness_max: float = 1.05

@export var top_remove_margin: float = 180.0

var rise_speed: float
var sway_speed: float
var sway_phase: float
var flicker_phase: float
var start_x: float

func _ready() -> void:
	rise_speed = randf_range(min_rise_speed, max_rise_speed)
	sway_speed = randf_range(sway_speed_min, sway_speed_max)
	sway_phase = randf() * TAU
	flicker_phase = randf() * TAU
	start_x = global_position.x

	glow.z_index = -1

func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0

	global_position.y -= rise_speed * delta

	global_position.x = start_x + sin(t * sway_speed + sway_phase) * sway_amount

	var flicker_a := sin(t * 7.0 + flicker_phase)
	var flicker_b := sin(t * 11.0 + flicker_phase * 1.37)
	var flicker := float(clamp((flicker_a * 0.65 + flicker_b * 0.35 + 1.0) * 0.5, 0.0, 1.0))

	var glow_alpha := float(lerp(glow_alpha_min, glow_alpha_max, flicker))
	var glow_scale := float(lerp(glow_scale_min, glow_scale_max, flicker))
	var brightness := float(lerp(sprite_brightness_min, sprite_brightness_max, flicker))

	glow.modulate.a = glow_alpha
	glow.scale = Vector2.ONE * glow_scale

	lantern_sprite.modulate = Color(brightness, brightness, brightness, 1.0)

	if global_position.y < -top_remove_margin:
		queue_free()
