extends Control

# =================================================
# SETTINGS
# =================================================

@export_group("Hardness Pick")

@export_range(1.0, 20.0, 0.5)
var minimum_scratch_distance: float = 4.0

@export_group("Drop Animation")

@export var enable_drop_animation: bool = true

@export_range(0.01, 0.5, 0.01)
var drop_animation_duration: float = 0.12

@export_range(0.8, 1.0, 0.01)
var drop_scale_factor: float = 0.97

# =================================================
# NODE REFERENCES
# =================================================

@onready var drop_area: Polygon2D = $DropArea

@onready var no_drop_zones: Node2D = $NoDropZones

@onready var magnifier: MagnifyingGlass = $MagnifyingGlass

@onready var pick: HardnessPick = $HardnessPick

@onready var gem: GemSurface = $Gem

@onready var encyclopedia: MineralEncyclopedia = $Encyclopedia

# =================================================
# DRAG STATE
# =================================================

var held_tool: Node2D = null

# Local position where the player grabbed the tool.
var grab_local_position: Vector2 = Vector2.ZERO

# Last valid position and rotation.
var last_valid_transform: Transform2D = Transform2D.IDENTITY

# Tracks scratch movement of each pick tip.
var previous_tip_positions: Dictionary = {}

# Last recorded scratch outcome.
var last_scratch_outcome: String = ""

# =================================================
# INITIALIZATION
# =================================================

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	if not gem.tested.is_connected(_on_gem_tested):
		gem.tested.connect(_on_gem_tested)

# =================================================
# INPUT HANDLING
# =================================================

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)

# =================================================
# MOUSE BUTTON HANDLING
# =================================================

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	var mouse := get_global_mouse_position()

	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if event.pressed:
				# Prevent grabbing another object
				# while on existing tool is held.
				if held_tool != null:
					return

				# Magnifying glass has priority.
				if magnifier.hit_test(mouse):
					_grab_tool(magnifier, mouse)

				# Hardness pick.
				elif pick.hit_test(mouse):
					_grab_tool(pick, mouse)

				# Encyclopedia page interaction.
				elif encyclopedia.handle_page_click(mouse):
					get_viewport().set_input_as_handled()
			else:
				# Release the currently held tool.
				if held_tool != null:
					_drop_tool()

					get_viewport().set_input_as_handled()
		MOUSE_BUTTON_RIGHT:
			# Only rotate the hardness pick
			# while it being held.
			if event.pressed and held_tool == pick:
				_rotate_held_pick(mouse)
				get_viewport().set_input_as_handled()

# =================================================
# GRAB TOOL
# =================================================

func _grab_tool(tool: Node2D, mouse: Vector2) -> void:
	held_tool = tool

	# Save the point where the mouse
	# grabbed the tool in local coordinates.
	grab_local_position = tool.to_local(mouse)

	# Remember the last valid transform.
	last_valid_transform = tool.global_transform

	# Initialize the position of both tips
	if tool == pick:
		_sync_pick_tip_positions()

	get_viewport().set_input_as_handled()

# =================================================
# MOUSE MOTION
# =================================================

func _handle_mouse_motion(_event: InputEventMouseMotion) -> void:
	if held_tool == null:
		return

	var mouse := get_global_mouse_position()

	# Keep the grabbed point directly
	# underneath the mouse cursor.
	var grabbed_world_position := held_tool.to_global(grab_local_position)

	held_tool.global_position += (mouse - grabbed_world_position)

	# Store the latest valid position and rotation.
	if _can_drop(held_tool):
		last_valid_transform = held_tool.global_transform

	# Test for scratching if holding a pick.
	if held_tool == pick:
		_handle_pick_scratch()

	get_viewport().set_input_as_handled()

# =================================================
# ROTATE HADRNESS PICK
# =================================================

func _rotate_held_pick(mouse: Vector2) -> void:
	if held_tool != pick:
		return

	# Rotate around the pick's pivot.
	pick.rotate_tool()

	# Compensate for the rotation so that
	# the grabbed point stays under the mouse.
	var grabbed_world_position := pick.to_global(grab_local_position)

	pick.global_position += (mouse - grabbed_world_position)

	# Save rotation only if valid.
	if _can_drop(pick):
		last_valid_transform = pick.global_transform

	# Rotation must not product scratches.
	_sync_pick_tip_positions()

# =================================================
# DROP TOOL
# =================================================

func _drop_tool() -> void:
	if held_tool == null:
		return

	var tool := held_tool

	# If released over a forbidden area,
	# restore its Last valid transform.
	if not _can_drop(tool):
		tool.global_transform = last_valid_transform

	# Small landing animation.
	if enable_drop_animation:
		_play_drop_animation(tool)

	# Reset interaction state.
	held_tool = null

	grab_local_position = Vector2.ZERO

	previous_tip_positions.clear()

# =================================================
# DROP ANIMATION
# =================================================

func _play_drop_animation(tool: Node2D) -> void:
	var original_scale := tool.scale

	var tween := create_tween()

	tween.tween_property(
		tool,
		"scale",
		original_scale * drop_scale_factor,
		drop_animation_duration * 0.4
	).set_trans(Tween.TRANS_SINE)

	tween.tween_property(
		tool,
		"scale",
		original_scale,
		drop_animation_duration * 0.6
	).set_trans(Tween.TRANS_SINE)

# =================================================
# VALID DROP AREA
# =================================================

func _can_drop(tool: Node2D) -> bool:
	var points: Array[Vector2] = []

	# Get collision sample points for each tool.
	if tool is HardnessPick:
		points = (tool as HardnessPick).get_drop_points()
	elif tool is MagnifyingGlass:
		points = (tool as MagnifyingGlass).get_drop_points()
	else:
		return false

	if points.is_empty():
		return false

	# Every sampled point must remain
	# inside the designated desk area.
	for world_point in points:
		if not _is_inside_drop_area(world_point):
			return false

		if _is_inside_no_drop_zones(world_point):
			return false

	return true

# =================================================
# CHECK DESK AREA
# =================================================

func _is_inside_drop_area(world_point: Vector2) -> bool:
	if drop_area.polygon.size() < 3:
		return false

	var local_point := drop_area.to_local(world_point)

	return Geometry2D.is_point_in_polygon(local_point, drop_area.polygon)

# =================================================
# CHECK FORBIDDEN AREAS
# =================================================

func _is_inside_no_drop_zones(world_point: Vector2) -> bool:
	for child in no_drop_zones.get_children():
		if not child is Polygon2D:
			continue

		var zone := child as Polygon2D

		if zone.polygon.size() < 3:
			continue

		var local_point := zone.to_local(world_point)

		if Geometry2D.is_point_in_polygon(local_point, zone.polygon):
			return true

	return false

# =================================================
# HARDNESS PICK TIP POSITION TRACKING
# =================================================

func _sync_pick_tip_positions() -> void:
	previous_tip_positions["top"] = pick.get_tip_position("top")
	previous_tip_positions["bottom"] = pick.get_tip_position("bottom")

# =================================================
# HARDNESS PICK SCRATCH TEST
# =================================================

func _handle_pick_scratch() -> void:
	if held_tool != pick:
		return

	# Each end of the hardness pick
	# is tested independently.
	for tip_name in ["top", "bottom"]:
		var current_position: Vector2 = pick.get_tip_position(tip_name)

		var previous_position: Vector2 = previous_tip_positions.get(tip_name, current_position)

		# Check if both position are
		# on the gem surface

		var previous_inside := gem.contains_world(previous_position)

		var current_inside := gem.contains_world(current_position)

		if not previous_inside or not current_inside:
			# Reset the starting point when
			# the tip enters or leaves gem.
			previous_tip_positions[tip_name] = current_position

			continue

		# Accumulate small mouse movements
		# until sufficient drag distance exists.
		var movement := previous_position.distance_to(current_position)

		if movement < minimum_scratch_distance:
			continue

		# Get the Mohs hardness of the tip.
		var hardness := pick.get_tip_hardness(tip_name)

		# Apply the test to the mineral.
		var outcome := gem.apply_scratch(previous_position, current_position, hardness)

		if not outcome.is_empty():
			last_scratch_outcome = outcome

		# Start the next scratch segment
		# from the current tip position.
		previous_tip_positions[tip_name] = current_position

# =================================================
# MINERAL TEST RESULT
# =================================================

func _on_gem_tested(pick_hardness: int, outcome: String) -> void:
	match outcome:
		"SCRATCHED":
			print("Mohs ", pick_hardness, ": Mineral was scratched.")
		"RESIDUE":
			print("Mohs ", pick_hardness, ": Pick left surface residue.")
		"INCONCLUSIVE":
			print("Mohs ", pick_hardness, ": Test was inconclusive.")
		_:
			print("Mohs ", pick_hardness, ": ", outcome)

	# TODO:
	# Save observations using ResearchManager.
	#
	# Example of future evidence:
	# - mohs_4_no_scratch
	# - mohs_7_inconclusive
	# - mohs_8_scratch

# =================================================
# UTILITY
# =================================================

func is_holding_tool() -> bool:
	return held_tool != null

func is_holding_magnifier() -> bool:
	return held_tool == magnifier

func is_holding_hardness_pick() -> bool:
	return held_tool == pick

func get_last_scratch_outcome() -> String:
	return last_scratch_outcome
