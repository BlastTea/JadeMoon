extends Node2D

const FESTIVAL_TIMELINE := "res://dialogic/timelines/act_01/festival_intro.dtl"
const INTRO_SEEN := "Story.festival_intro_seen"
const ARRIVAL_SEEN := "Story.arrived_at_harbor"
const RESTED_AT_INN := "Story.rested_at_harbor_inn"
const DIRECTIONS_ASKED := "Story.asked_levant_directions"
const ARRIVAL_TIMELINE := "res://dialogic/timelines/act_01/we_have_just_arrived.dtl"
const STORY_VARIABLES := preload("res://scripts/core/story_variables.gd")

@export_range(0.1, 12.0, 0.1) var boat_travel_duration: float = 7.0
@export_range(400.0, 2000.0, 32.0) var boat_travel_distance: float = 900.0
@export_range(0.1, 5.0, 0.1) var overnight_pause: float = 1.5

@onready var intro_area: Area2D = $FestivalIntroArea
@onready var yin_hua: YinHuaNPC = $Actors/YinHua
@onready var entry_point: Marker2D = $FestivalIntroPoints/YinHuaEntry
@onready var meeting_point: Marker2D = $FestivalIntroPoints/YinHuaMeeting
@onready var waiting_point: Marker2D = $FestivalIntroPoints/YinHuaWaiting
@onready var sail_boat: Sprite2D = $Actors/Decorations/SailBoatW
@onready var inn_spawn: Marker2D = $SpawnPoints/AfterInn
@onready var inn_luna_spawn: Marker2D = $SpawnPoints/AfterInnLuna

var _nearby_player: AlucaPlayer
var _intro_running := false
var _attempted_this_entry := false
var _boat_dock_x: float
var _departure_running := false
var _rest_running := false


func _ready() -> void:
	STORY_VARIABLES.ensure_defaults()
	_boat_dock_x = sail_boat.position.x
	if Dialogic.VAR.get_variable(ARRIVAL_SEEN, false):
		sail_boat.hide()
	if Dialogic.VAR.get_variable(RESTED_AT_INN, false):
		_apply_morning_lighting()
	intro_area.body_entered.connect(_on_intro_body_entered)
	intro_area.body_exited.connect(_on_intro_body_exited)
	Dialogic.timeline_ended.connect(_on_timeline_ended)
	if Dialogic.VAR.get_variable(INTRO_SEEN, false):
		yin_hua.global_position = waiting_point.global_position
		yin_hua.show()
		yin_hua.face_towards(yin_hua.global_position + Vector2.LEFT)
		yin_hua.set_interaction_enabled(true)
	else:
		yin_hua.hide()


func get_arrival_timeline() -> String:
	return "" if Dialogic.VAR.get_variable(ARRIVAL_SEEN, false) else ARRIVAL_TIMELINE


func depart_arrival_boat() -> void:
	if Dialogic.VAR.get_variable(ARRIVAL_SEEN, false):
		return
	Dialogic.VAR.set_variable(ARRIVAL_SEEN, true)
	_finish_arrival_boat_departure()


func _finish_arrival_boat_departure() -> void:
	await _sail_to_x(_boat_dock_x - boat_travel_distance)
	sail_boat.hide()


func rest_at_inn() -> void:
	if _rest_running or not Dialogic.VAR.get_variable(DIRECTIONS_ASKED, false):
		return
	if Dialogic.VAR.get_variable(RESTED_AT_INN, false):
		return
	var main := get_tree().current_scene
	if not is_instance_valid(main) or not main.has_method("begin_cinematic"):
		return
	if not main.call(&"begin_cinematic"):
		return
	_rest_running = true
	var layout := Dialogic.Styles.get_layout_node()
	if is_instance_valid(layout):
		layout.hide()

	await main.call(&"fade_to_black", tr("STORY_NEXT_MORNING"))
	await get_tree().create_timer(overnight_pause).timeout
	Dialogic.VAR.set_variable(RESTED_AT_INN, true)
	_apply_morning_lighting()
	_place_party_after_inn(main)
	await main.call(&"fade_from_black")
	if is_instance_valid(layout):
		layout.show()
	_rest_running = false
	main.call(&"end_cinematic")


func _place_party_after_inn(main: Node) -> void:
	var player := main.get("player") as AlucaPlayer
	var luna := main.get("luna") as LunaFollower
	player.global_position = inn_spawn.global_position
	luna.global_position = inn_luna_spawn.global_position
	player.facing_direction = Vector2.DOWN
	luna.start_following(player)
	player.set_movement_enabled(false)
	luna.set_movement_enabled(false)
	player.reset_physics_interpolation()
	luna.reset_physics_interpolation()
	player.get_node("Camera2D").reset_smoothing()


func _apply_morning_lighting() -> void:
	$NightTint.hide()
	var pending: Array[Node] = [self]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		pending.append_array(node.get_children())
		if node is PointLight2D:
			node.enabled = false
			node.hide()
		elif node is CanvasItem and String(node.name).to_lower().begins_with("glow"):
			node.hide()
			node.set_process(false)


func prepare_boat_departure() -> bool:
	if _departure_running or not Dialogic.VAR.get_variable(RESTED_AT_INN, false):
		return false
	_departure_running = true
	# Approach from the east so this west-facing boat always travels bow-first.
	sail_boat.position.x = _boat_dock_x + boat_travel_distance
	sail_boat.show()
	await _sail_to_x(_boat_dock_x)
	await get_tree().create_timer(0.5).timeout
	return true


func cancel_boat_departure() -> void:
	_departure_running = false
	sail_boat.hide()


func _sail_to_x(destination_x: float) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Only x moves here; waving_on_water.gd retains control of the vertical bob.
	tween.tween_property(sail_boat, "position:x", destination_x, boat_travel_duration)
	await tween.finished


func _on_intro_body_entered(body: Node2D) -> void:
	if body is AlucaPlayer:
		_nearby_player = body
		call_deferred("_try_start_intro")


func _on_intro_body_exited(body: Node2D) -> void:
	if body == _nearby_player:
		_nearby_player = null
		_attempted_this_entry = false


func _try_start_intro() -> void:
	if _intro_running or _attempted_this_entry:
		return
	if Dialogic.VAR.get_variable(INTRO_SEEN, false):
		return
	if not is_instance_valid(_nearby_player) or not intro_area.overlaps_body(_nearby_player):
		return
	if Dialogic.current_timeline != null or not _nearby_player.movement_enabled:
		return

	_intro_running = true
	_attempted_this_entry = true
	Dialogic.start(FESTIVAL_TIMELINE)


# Dialogic's Call event awaits this method before showing Yin Hua's dialogue.
func bring_yin_hua() -> void:
	if not _intro_running:
		return
	var layout := Dialogic.Styles.get_layout_node()
	if is_instance_valid(layout):
		layout.hide()
	yin_hua.global_position = entry_point.global_position
	yin_hua.show()
	for actor in $Actors.get_children():
		if actor is CharacterBody2D and actor != yin_hua:
			yin_hua.add_collision_exception_with(actor)

	var reached := await yin_hua.walk_to(meeting_point.global_position)
	if not _intro_running:
		return
	if is_instance_valid(layout):
		layout.show()
	if not reached:
		push_warning("Yin Hua could not reach her festival meeting point. Check the entry markers and collisions.")
		Dialogic.call_deferred("end_timeline")
		return

	if is_instance_valid(_nearby_player):
		yin_hua.face_towards(_nearby_player.global_position)
	for actor in $Actors.get_children():
		if actor is AlucaPlayer or actor is LunaFollower:
			var direction: Vector2 = yin_hua.global_position - actor.global_position
			if not direction.is_zero_approx():
				actor.facing_direction = direction.normalized()
			actor.set_movement_enabled(false)


func _on_timeline_ended() -> void:
	if _intro_running:
		_intro_running = false
		yin_hua.stop()
		if Dialogic.VAR.get_variable(INTRO_SEEN, false):
			call_deferred("_send_yin_hua_to_waiting")
	# Also handles entering this area while the arrival dialogue is still active.
	call_deferred("_try_start_intro")


func _send_yin_hua_to_waiting() -> void:
	yin_hua.set_interaction_enabled(false)
	var reached := await yin_hua.walk_to(waiting_point.global_position)
	if not reached:
		push_warning("Yin Hua could not reach YinHuaWaiting. Check the marker and collisions.")
	yin_hua.face_towards(yin_hua.global_position + Vector2.LEFT)
	yin_hua.set_interaction_enabled(true)
