extends Node2D

const FESTIVAL_TIMELINE := "res://dialogic/timelines/act_01/festival_intro.dtl"
const INTRO_SEEN := "Story.festival_intro_seen"

@onready var intro_area: Area2D = $FestivalIntroArea
@onready var yin_hua: YinHuaNPC = $Actors/YinHua
@onready var entry_point: Marker2D = $FestivalIntroPoints/YinHuaEntry
@onready var meeting_point: Marker2D = $FestivalIntroPoints/YinHuaMeeting
@onready var waiting_point: Marker2D = $FestivalIntroPoints/YinHuaWaiting

var _nearby_player: AlucaPlayer
var _intro_running := false
var _attempted_this_entry := false


func _ready() -> void:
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
