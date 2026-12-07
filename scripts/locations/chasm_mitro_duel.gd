extends Node2D

const CHASM := "res://scenes/locations/chasm.tscn"
const MITRO_DEFEATED := "Story.chasm_mitro_defeated"

@onready var gilang: CharacterBody2D = $Actors/Gilang
@onready var mitro: CharacterBody2D = $Actors/Mitro
@onready var health: ProgressBar = $HUD/Status/Health
@onready var energy: ProgressBar = $HUD/Status/Energy
@onready var boss_health: ProgressBar = $HUD/Status/MitroHealth
@onready var status: Label = $HUD/Status/Attack

var _main: Node
var _party_collision: Dictionary[CharacterBody2D, Vector2i] = {}
var _finished := false


func _ready() -> void:
	health.max_value = gilang.health
	energy.max_value = gilang.MAX_ENERGY
	boss_health.max_value = mitro.boss_hp
	call_deferred("_suspend_party")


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
	if _finished:
		return
	if mitro.boss_hp <= 0:
		_finish_victory()
	elif gilang.health <= 0:
		_finished = true
		status.text = "Gilang fell. [R] Retry · [Esc] Return"
	elif mitro.fsm.current_state != null and mitro.fsm.current_state.name == &"Recovery":
		status.text = "Mitro is open"
	elif mitro.action >= 0:
		status.text = mitro.ACTION_NAMES[mitro.action]


func _finish_victory() -> void:
	_finished = true
	gilang.can_move = false
	status.text = "Mitro defeated"
	await get_tree().create_timer(0.8).timeout
	if is_instance_valid(_main):
		Dialogic.VAR.set_variable(MITRO_DEFEATED, true)
		_main.change_location(load(CHASM), &"FromArena")


func _unhandled_key_input(event: InputEvent) -> void:
	if not _finished or gilang.health > 0 or not is_instance_valid(_main):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R:
			_main.change_location(load(scene_file_path))
		elif event.physical_keycode == KEY_ESCAPE:
			_main.change_location(load(CHASM), &"FromArena")
