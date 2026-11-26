class_name HardnessPick
extends Node2D

@export_group("Hardness")

@export_range(2, 9, 1)
var top_hardness: int = 2

@export_range(2, 9, 1)
var bottom_hardness: int = 3

@export_group("Interaction")

@export_range(1.0, 180.0, 1.0)
var rotation_step: float = 45.0

@export var drop_half_width: float = 12.0

@onready var top_tip: Polygon2D = $TopTip
@onready var bottom_tip: Polygon2D = $BottomTip

@onready var top_grip: Sprite2D = $TopGrip
@onready var bottom_grip: Sprite2D = $BottomGrip

@onready var color_label: Polygon2D = $ColorLabel

@onready var top_label: Label = $TopLabel
@onready var bottom_label: Label = $BottomLabel

@onready var top_marker: Marker2D = $TopMarker
@onready var bottom_marker: Marker2D = $BottomMarker

func _ready() -> void:
	top_label.text = str(top_hardness)
	bottom_label.text = str(bottom_hardness)

	top_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func hit_test(world_point: Vector2) -> bool:
	# Check both grip sprites.
	for grip in [top_grip, bottom_grip]:
		if grip.texture == null:
			continue

		if grip.is_pixel_opaque(grip.to_local(world_point)):
			return true

	# Check polygon elements
	for part in [top_tip, bottom_tip, color_label]:
		if part.polygon.size() < 3:
			continue

		if Geometry2D.is_point_in_polygon(part.to_local(world_point) - part.offset, part.polygon):
			return true

	return false

func rotate_tool() -> void:
	rotation_degrees += rotation_step

func get_tip_position(tip_name: String) -> Vector2:
	match tip_name:
		"top":
			return top_marker.global_position
		"bottom":
			return bottom_marker.global_position

	push_error("Unknown hardness pick tip: " + tip_name)
	return global_position

func get_tip_hardness(tip_name: String) -> int:
	match tip_name:
		"top":
			return top_hardness
		"bottom":
			return bottom_hardness

	push_error("Unknown hardness pick tip: " + tip_name)
	return 0

func get_drop_points() -> Array[Vector2]:
	var points: Array[Vector2] = []

	var top := top_marker.global_position
	var bottom := bottom_marker.global_position

	var direction := (bottom - top).normalized()
	var side := direction.orthogonal() * drop_half_width

	# Sample the full length of the pick.
	# This prevents the center of the tool from
	# being dropped across forbidden regions

	for i in range(13):
		var t := float(i) / 12.0
		var center := top.lerp(bottom, t)

		points.append(center)
		points.append(center + side)
		points.append(center - side)

	return points
