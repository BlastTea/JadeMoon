class_name MagnifyingGlass
extends Node2D

@export_range(1.0, 5.0, 0.1)
var zoom: float = 2.5

@export var lens_radius: float = 30.0

# Position of the lens center relative to this Node2D.
# Adjust this value to match the glass
@export var lens_center_local := Vector2(-17, -27)

# A point near the end of the handle.
@export var handle_end_local := Vector2(80, 120)

@onready var lens: ColorRect = $LensZoom
@onready var frame: Sprite2D = $Frame

var lens_material: ShaderMaterial

func _ready() -> void:
	lens.mouse_filter = Control.MOUSE_FILTER_IGNORE

	lens.size = Vector2.ONE * lens_radius * 2.0
	lens.position = (lens_center_local - Vector2.ONE * lens_radius)

	lens_material = lens.material.duplicate() as ShaderMaterial
	lens.material = lens_material

	lens_material.set_shader_parameter("zoom", zoom)

func _process(_delta: float) -> void:
	var screen_position: Vector2 = (get_global_transform_with_canvas() * lens_center_local)

	var viewport_size := get_viewport_rect().size

	if viewport_size.x <= 0 or viewport_size.y <= 0:
		return

	var center_uv := screen_position / viewport_size

	lens_material.set_shader_parameter("lens_center_uv", center_uv)

func hit_test(world_point: Vector2) -> bool:
	# Frame pixels or the lens itself can be grabbed.
	var on_frame := frame.is_pixel_opaque(frame.to_local(world_point))

	var lens_center := to_global(lens_center_local)

	var on_lens := (lens_center.distance_to(world_point) < lens_radius * 0.9)

	return on_frame or on_lens

func get_drop_points() -> Array[Vector2]:
	var c := to_global(lens_center_local)

	return [
		global_position,
		c,
		c + Vector2(lens_radius, 0),
		c - Vector2(lens_radius, 0),
		c + Vector2(0, lens_radius),
		c - Vector2(0, lens_radius),
		to_global(handle_end_local)
	]
