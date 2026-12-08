extends Node

const TRACKS := {
	&"harbor": preload("res://assets/audio/bgm/lanterns_on_the_water.ogg"),
	&"levant": preload("res://assets/audio/bgm/levant_bazaar.wav"),
	&"library": preload("res://assets/audio/bgm/akademiya_library.wav"),
	&"chasm": preload("res://assets/audio/bgm/chasm_depths.wav"),
	&"duel": preload("res://assets/audio/bgm/mitro_duel.wav"),
	&"polishing": preload("res://assets/audio/bgm/jade_polishing.wav"),
	&"ending": preload("res://assets/audio/bgm/jade_moon_epilogue.wav"),
}
const LOCATIONS := {
	"zhong_hua_harbor": &"harbor",
	"levant_city": &"levant",
	"levant_library": &"library",
	"chasm": &"chasm",
	"chasm_mitro_arena": &"chasm",
}
const FADE_SECONDS := 0.85
const DIALOGUE_GAIN := 0.50
const LEVEL_DB := {
	&"harbor": -12.0, &"levant": -13.0, &"library": -17.0, &"chasm": -17.0,
	&"duel": -7.0, &"polishing": -16.0, &"ending": -14.0,
}

var _players: Array[AudioStreamPlayer] = []
var _cues: Array[StringName] = [&"", &""]
var _mix := PackedFloat32Array([0.0, 0.0])
var _active_slot := -1
var _duck_gain := 1.0
var _streams: Dictionary = {}


func _ready() -> void:
	for slot in range(2):
		var player := AudioStreamPlayer.new()
		player.bus = &"BGM"
		player.volume_db = -80.0
		add_child(player)
		_players.append(player)


func play_location(scene_path: String) -> void:
	play_cue(LOCATIONS.get(scene_path.get_file().get_basename(), &""))


func play_cue(cue: StringName) -> void:
	if _active_slot >= 0 and _cues[_active_slot] == cue:
		return
	if cue.is_empty():
		_active_slot = -1
		return
	var existing_slot := _cues.find(cue)
	if existing_slot >= 0 and _players[existing_slot].playing:
		_active_slot = existing_slot
		return

	var stream := _get_stream(cue)
	if stream == null:
		push_warning("Music cue unavailable: %s" % cue)
		return
	var slot := 0 if _mix[0] <= _mix[1] else 1
	var player := _players[slot]
	player.stop()
	player.stream = stream
	player.volume_db = -80.0
	_mix[slot] = 0.0
	_cues[slot] = cue
	_active_slot = slot
	player.play()


func _process(delta: float) -> void:
	var duck_target := DIALOGUE_GAIN if Dialogic.current_timeline != null else 1.0
	_duck_gain = move_toward(_duck_gain, duck_target, delta * 2.0)
	for slot in range(_players.size()):
		var player := _players[slot]
		if not player.playing:
			continue
		var target := 1.0 if slot == _active_slot else 0.0
		_mix[slot] = move_toward(_mix[slot], target, delta / FADE_SECONDS)
		var base_db: float = LEVEL_DB.get(_cues[slot], -12.0)
		player.volume_db = base_db + linear_to_db(maxf(0.0001, sqrt(_mix[slot]) * _duck_gain))
		if _mix[slot] <= 0.0 and slot != _active_slot:
			player.stop()
			_cues[slot] = &""


func _get_stream(cue: StringName) -> AudioStream:
	if _streams.has(cue):
		return _streams[cue]
	if not TRACKS.has(cue):
		return null
	var original := TRACKS[cue] as AudioStream
	if original == null:
		return null
	var stream := original.duplicate() as AudioStream
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	_streams[cue] = stream
	return stream
