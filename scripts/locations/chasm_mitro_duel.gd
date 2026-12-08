extends Node2D

const CHASM := "res://scenes/locations/chasm.tscn"
const MITRO_DEFEATED := "Story.chasm_mitro_defeated"
const INTRO_SEEN := "Story.chasm_mitro_intro_seen"
const STORY_FRAMES := preload("res://scenes/ui/story_frames.tscn")
const COMBAT_SFX := {
	&"slash": [preload("res://assets/audio/sfx/chasm/sword_swing.wav"), -12.0],
	&"bow": [preload("res://assets/audio/sfx/chasm/bow_release.wav"), -12.0],
	&"dash": [preload("res://assets/audio/sfx/chasm/jokowi saya akan lawan - Meme Effect Sound.mp3"), -10.0],
	&"charge": [preload("res://assets/audio/sfx/chasm/jade_charge.wav"), -15.0],
	&"impact": [preload("res://assets/audio/sfx/chasm/jade_impact.wav"), -9.0],
	&"cave_in": [preload("res://assets/audio/sfx/chasm/cave_in.wav"), -13.0],
	&"hit": [preload("res://assets/audio/sfx/chasm/confirmed_hit.wav"), -14.0],
}

@onready var gilang: CharacterBody2D = $Actors/Gilang
@onready var mitro: CharacterBody2D = $Actors/Mitro
@onready var health: ProgressBar = $HUD/Status/Health
@onready var energy: ProgressBar = $HUD/Status/Energy
@onready var boss_health: ProgressBar = $HUD/Status/MitroHealth
@onready var status: Label = $HUD/Status/Attack
@onready var retry_button: Button = $HUD/Status/Retry

var _main: Node
var _party_collision: Dictionary[CharacterBody2D, Vector2i] = {}
var _finished := false
var _showing_intro := false
var _sfx_player: AudioStreamPlayer
var _sfx_rng := RandomNumberGenerator.new()
var _dash_voice_id := -1


func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	var polyphonic := AudioStreamPolyphonic.new()
	polyphonic.polyphony = 12
	_sfx_player.stream = polyphonic
	_sfx_player.bus = &"SFX"
	add_child(_sfx_player)
	gilang.connect(&"combat_sound", _play_combat_sound)
	mitro.connect(&"combat_sound", _play_combat_sound)
	retry_button.pressed.connect(_retry)
	health.max_value = gilang.health
	energy.max_value = gilang.MAX_ENERGY
	boss_health.max_value = mitro.boss_hp
	add_to_group(&"combat_arena")
	_showing_intro = true
	$Actors.process_mode = Node.PROCESS_MODE_DISABLED
	call_deferred("_start_encounter")


func _play_combat_sound(cue: StringName) -> void:
	if _showing_intro or _finished or not COMBAT_SFX.has(cue):
		return
	if not _sfx_player.playing:
		_sfx_player.play()
	var playback := _sfx_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if playback != null:
		var sound: Array = COMBAT_SFX[cue]
		if cue == &"dash":
			if _dash_voice_id != -1 and playback.is_stream_playing(_dash_voice_id):
				playback.stop_stream(_dash_voice_id)
			_dash_voice_id = playback.play_stream(sound[0], 0.0, sound[1])
		else:
			playback.play_stream(sound[0], 0.0, sound[1], _sfx_rng.randf_range(0.96, 1.04))


func _start_encounter() -> void:
	_suspend_party()
	if is_instance_valid(_main) and _main.location_transition_active:
		await _main.location_transition_finished
	if not Dialogic.VAR.get_variable(INTRO_SEEN, false):
		await _show_intro()
	if is_instance_valid(_main):
		_main.location_music.play_cue(&"duel")
	$Actors.process_mode = Node.PROCESS_MODE_INHERIT
	_showing_intro = false


func _show_intro() -> void:
	var story := STORY_FRAMES.instantiate()
	add_child(story)
	story.play_approach()
	await story.finished
	Dialogic.VAR.set_variable(INTRO_SEEN, true)


func _suspend_party() -> void:
	var current := get_tree().current_scene
	if not is_instance_valid(current) or not current.has_method("change_location"):
		return
	_main = current
	for party_member: CharacterBody2D in [_main.player, _main.luna]:
		_party_collision[party_member] = Vector2i(
			party_member.collision_layer, party_member.collision_mask
		)
		party_member.hide()
		party_member.set_movement_enabled(false)
		party_member.collision_layer = 0
		party_member.collision_mask = 0
	$ArenaCamera.make_current()


func _exit_tree() -> void:
	for party_member in _party_collision:
		if is_instance_valid(party_member):
			var collision := _party_collision[party_member]
			party_member.collision_layer = collision.x
			party_member.collision_mask = collision.y
			party_member.show()
			var camera := party_member.get_node_or_null("Camera2D") as Camera2D
			if camera != null:
				camera.call_deferred("make_current")


func _process(_delta: float) -> void:
	health.value = gilang.health
	energy.value = gilang.energy
	boss_health.value = mitro.boss_hp
	if _finished or _showing_intro:
		return
	if mitro.boss_hp <= 0:
		_finish_victory()
	elif gilang.health <= 0:
		_finished = true
		$Actors.process_mode = Node.PROCESS_MODE_DISABLED
		if is_instance_valid(_main):
			_main.location_music.play_cue(&"chasm")
		status.text = "Gilang tumbang. [Esc] Kembali"
		retry_button.show()
		retry_button.grab_focus()
	elif mitro.fsm.current_state != null and mitro.fsm.current_state.name == &"Recovery":
		status.text = "Mitro is open"
	elif mitro.action >= 0:
		status.text = mitro.ACTION_NAMES[mitro.action]


func _finish_victory() -> void:
	_finished = true
	gilang.can_move = false
	$Actors.process_mode = Node.PROCESS_MODE_DISABLED
	status.text = "Mitro defeated"
	if is_instance_valid(_main):
		_main.location_music.play_cue(&"chasm")
	var story := STORY_FRAMES.instantiate()
	add_child(story)
	story.play_victory()
	await story.finished
	if is_instance_valid(_main):
		Dialogic.VAR.set_variable(MITRO_DEFEATED, true)
		_main.travel_to_location(CHASM, &"FromArena")


func _unhandled_key_input(event: InputEvent) -> void:
	if not _finished or gilang.health > 0 or not is_instance_valid(_main):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R:
			_retry()
		elif event.physical_keycode == KEY_ESCAPE:
			_main.travel_to_location(CHASM, &"ArenaRetreat")


func _retry() -> void:
	if _finished and gilang.health <= 0 and is_instance_valid(_main):
		_main.travel_to_location(scene_file_path)
