class_name GemSurface
extends Node2D

signal tested(pick_hardness: int, outcome: String)

@export_range(1, 10, 1)
var mineral_hardness: int = 7

@export var gem_size: float = 210.0
@export var bevel: float = 20.0

@export var gem_color := Color("#BAD8E3")

var scratch_marks: Array[Dictionary] = []

func contains_world(world_point: Vector2) -> bool:
	var p := to_local(world_point)
	var half := gem_size * 0.5 - bevel

	return (absf(p.x) <= half) and absf(p.y) <= half

func apply_scratch(from_world: Vector2, to_world: Vector2, pick_hardness: int) -> String:
	if not contains_world(to_world):
		return ""

	var outcome := ""

	if pick_hardness > mineral_hardness:
		outcome = "SCRATCHED"
	elif pick_hardness < mineral_hardness:
		outcome = "RESIDUE"
	else:
		outcome = "INCONCLUSIVE"

	if outcome != "INCONCLUSIVE":
		var start := to_local(from_world)
		var finish := to_local(to_world)

		if not contains_world(from_world):
			start = finish - Vector2(8, 0)

		scratch_marks.append({
			"from": start,
			"to": finish,
			"outcome": outcome
		})

		if scratch_marks.size() > 150:
			scratch_marks.pop_front()

		queue_redraw()

	tested.emit(pick_hardness, outcome)

	return outcome

func _draw() -> void:
	var h := gem_size * 0.5
	var b := bevel

	# Beveled square outline.
	var outer := PackedVector2Array([
		Vector2(-h + b, -h),
		Vector2(h - b, -h),
		Vector2(h, -h + b),
		Vector2(h, h - b),
		Vector2(h - b, h),
		Vector2(-h + b, h),
		Vector2(-h, h - b),
		Vector2(-h, -h + b)
	])

	draw_colored_polygon(outer, Color("#617D8C"))

	var inner := Rect2(
		Vector2(-h + b, -h + b),
		Vector2.ONE * (gem_size - b * 2.0)
	)

	draw_rect(inner, gem_color)

	# Subtle illuminated bevel.
	draw_line(
		Vector2(-h + b, -h + b),
		Vector2(h - b, -h + b),
		Color("#F0FAFF"),
		5.0
	)

	draw_line(
		Vector2(-h + b, -h + b),
		Vector2(-h + b, h - b),
		Color("#E5F5FF"),
		5.0
	)

	# Draw all physical test marks.
	for mark in scratch_marks:
		var from: Vector2 = mark["from"]
		var to: Vector2 = mark["to"]

		if mark["outcome"] == "SCRATCHED":
			draw_line(
				from,
				to,
				Color("#395B70"),
				2.0,
				true
			)
		else:
			draw_line(
				from,
				to,
				Color("#B8AAA1"),
				3.0,
				true
			)
