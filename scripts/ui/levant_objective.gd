extends CanvasLayer

const OBJECTIVE_PATH := preload("res://scripts/ui/objective_path.gd")
const ROUTE_REFRESH_SECONDS := 0.2
const ARROW_DISTANCE := 124.0
const ARROW_POSITION_RESPONSE := 16.0
const ARROW_ROTATION_RESPONSE := 10.0
const WAYPOINT_REACHED_DISTANCE := 8.0

@export var inside_library := false
@export var inside_chasm := false
@export var inside_harbor := false

@onready var objective: Label = $Panel/Objective
@onready var panel: PanelContainer = $Panel
@onready var location := get_parent() as Node2D
@onready var ground := location.get_node_or_null("Floor" if inside_chasm else "Ground") as TileMapLayer

var _pathfinder: OBJECTIVE_PATH
var _route := PackedVector2Array()
var _waypoint := 0
var _arrow: Node2D
var _arrow_center := Vector2.ZERO
var _player: AlucaPlayer
var _destination: Node2D
var _objective_key := ""
var _refresh_in := 0.0
var _last_origin := Vector2.INF
var _last_target := Vector2.INF


func _ready() -> void:
	if inside_harbor:
		panel.set_anchor_and_offset(SIDE_LEFT, 0.5, 16.0)
		panel.set_anchor_and_offset(SIDE_RIGHT, 1.0, -16.0)
	else:
		panel.set_anchor_and_offset(SIDE_RIGHT, 0.5, -16.0)
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	SettingsManager.language_changed.connect(_on_language_changed)

	_arrow = Node2D.new()
	_arrow.hide()
	add_child(_arrow)
	var silhouette := PackedVector2Array([
		Vector2(0, -11), Vector2(8, 0), Vector2(3, 0), Vector2(3, 7),
		Vector2(-3, 7), Vector2(-3, 0), Vector2(-8, 0),
	])
	var outline := Polygon2D.new()
	outline.polygon = silhouette
	outline.color = Color("#241912")
	outline.scale = Vector2.ONE * 1.25
	_arrow.add_child(outline)
	var fill := Polygon2D.new()
	fill.polygon = silhouette
	fill.color = Color("#ffe29b")
	_arrow.add_child(fill)


func _physics_process(delta: float) -> void:
	var main := get_tree().current_scene
	if not is_instance_valid(_player) and main != null and main.has_method("change_location"):
		_player = main.get("player") as AlucaPlayer

	var step := _current_objective()
	var key: String = step[0]
	var destination := location.get_node_or_null(step[1]) as Node2D if not key.is_empty() else null
	if key != _objective_key or destination != _destination:
		_objective_key = key
		_destination = destination
		_update_text()
		_refresh_in = 0.0
		_last_target = Vector2.INF
		_route.clear()
		_waypoint = 0

	var show_navigation := not _objective_key.is_empty() and Dialogic.current_timeline == null
	if is_instance_valid(_player):
		show_navigation = show_navigation and _player.movement_enabled
	visible = show_navigation
	if not show_navigation:
		return

	_refresh_in -= delta
	if _refresh_in > 0.0:
		return
	_refresh_in = ROUTE_REFRESH_SECONDS
	_update_path()


func _process(delta: float) -> void:
	if not visible or not is_instance_valid(_destination) or not is_instance_valid(_player):
		_arrow.hide()
		return
	var destination_area := _destination as Area2D
	if destination_area != null and destination_area.overlaps_body(_player):
		_arrow.hide()
		return

	var origin := _player.global_position
	while _waypoint < _route.size() and origin.distance_to(_route[_waypoint]) <= WAYPOINT_REACHED_DISTANCE:
		_waypoint += 1
	var guide := _route[_waypoint] if _waypoint < _route.size() else _target_position()
	var camera_transform := _player.get_canvas_transform()
	var screen_origin := camera_transform * origin
	var direction := (camera_transform * guide - screen_origin).normalized()
	if direction.is_zero_approx():
		_arrow.hide()
		return

	var center := screen_origin + Vector2(0, -16)
	var heading := Vector2.UP.angle_to(direction)
	if _arrow.visible:
		_arrow_center = _arrow_center.lerp(center, 1.0 - exp(-ARROW_POSITION_RESPONSE * delta))
		_arrow.rotation = lerp_angle(_arrow.rotation, heading, 1.0 - exp(-ARROW_ROTATION_RESPONSE * delta))
	else:
		_arrow_center = center
		_arrow.rotation = heading
	_arrow.position = _arrow_center + Vector2.UP.rotated(_arrow.rotation) * ARROW_DISTANCE
	_arrow.show()


func _update_path() -> void:
	if ground == null or not is_instance_valid(_player) or not is_instance_valid(_destination):
		_route.clear()
		_waypoint = 0
		return
	var origin := _player.global_position
	var target := _target_position()
	if origin.distance_squared_to(_last_origin) < 64.0 and target.is_equal_approx(_last_target):
		return
	_last_origin = origin
	_last_target = target
	if _pathfinder == null:
		_pathfinder = OBJECTIVE_PATH.new()
		_pathfinder.build(ground, _player)

	var bounds := Rect2()
	var shape := _destination.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null and shape.shape != null:
		bounds = (shape.global_transform * shape.shape.get_rect()).grow(3.0)
	_route = _pathfinder.find_route(origin, target, bounds)
	# The first point is the player's grid cell. Guide to its exit unless the player is outside that cell.
	_waypoint = 1 if _route.size() > 1 and origin.distance_to(_route[0]) <= 12.0 else 0


func _target_position() -> Vector2:
	var shape := _destination.get_node_or_null("CollisionShape2D") as CollisionShape2D
	return shape.global_position if shape != null else _destination.global_position


func _on_language_changed(_locale: String) -> void:
	_update_text()


func _update_text() -> void:
	objective.text = "" if _objective_key.is_empty() else tr(_objective_key)


func _flag(name: String) -> bool:
	return bool(Dialogic.VAR.get_variable("Story." + name, false))


func _current_objective() -> Array:
	if _flag("jade_moon_completed"):
		return ["", ""]
	if inside_harbor:
		if not _flag("festival_intro_seen"):
			return ["NAV_HARBOR_FESTIVAL", "FestivalIntroArea"]
		if not _flag("visited_competition"):
			return ["NAV_HARBOR_NOTICE", "Actors/Decorations/NoticeBoard/InteractionArea"]
		if not _flag("asked_levant_directions"):
			return ["NAV_HARBOR_YIN_HUA", "Actors/YinHua/InteractionArea"]
		if not _flag("rested_at_harbor_inn"):
			return ["NAV_HARBOR_INN", "Actors/Decorations/Inn/InteractionArea"]
		return ["NAV_HARBOR_BOAT", "LevantDeparture"]

	var collected := _flag("chasm_jade_collected")
	var polished := _flag("chasm_jade_polished")
	if inside_chasm:
		if polished:
			return ["NAV_CHASM_EXIT", "ReturnToLevant"]
		if collected:
			# The gate sends the party below its position after the upper passage.
			var gate := location.get_node("ArenaEntrance") as Node2D
			if is_instance_valid(_player) and _player.global_position.y < gate.global_position.y:
				return ["NAV_CHASM_DESCEND", "ArenaEntrance"]
			return ["NAV_CHASM_POLISH", "PolishingTable"]
		if _flag("chasm_mitro_defeated"):
			return ["NAV_CHASM_JADE", "TakeJade"]
		if _flag("gilang_revealed"):
			return ["NAV_CHASM_ARENA", "ArenaEntrance"]
		return ["NAV_CHASM_STORE", "GilangReveal"]

	var has_request := _flag("accepted_chasm_jade_request")
	var heard_warning := _flag("heard_chasm_warning")
	var met_merchant := _flag("met_nusantara_merchant")
	if inside_library:
		if polished:
			return ["NAV_LIBRARY_DELIVER", "YixiaoConversation"]
		if collected:
			return ["NAV_LIBRARY_POLISH", "LibraryExit"]
		if has_request:
			if heard_warning:
				return ["NAV_LIBRARY_TO_CHASM", "LibraryExit"]
			if not met_merchant:
				return ["NAV_LIBRARY_TO_STORE", "LibraryExit"]
			return ["NAV_LIBRARY_TO_GUARD", "LibraryExit"]
		if _flag("met_zephyr_at_library"):
			return ["NAV_LIBRARY_YIXIAO", "YixiaoConversation"]
		return ["NAV_LIBRARY_ZEPHYR", "ZephyrConversation"]

	if polished:
		return ["NAV_CITY_DELIVER", "LibraryEntrance"]
	if collected:
		return ["NAV_CITY_POLISH", "ChasmTrail"]
	if heard_warning:
		return ["NAV_CITY_CHASM", "ChasmTrail"]
	if not met_merchant:
		return ["NAV_CITY_STORE", "NusantaraMerchantConversation"]
	if not has_request:
		return ["NAV_CITY_LIBRARY", "LibraryEntrance"]
	return ["NAV_CITY_GUARD", "MineWatchConversation"]
