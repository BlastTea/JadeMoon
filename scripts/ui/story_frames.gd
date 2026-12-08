extends CanvasLayer

signal finished

const MINE := preload("res://assets/tilesets/chasm/rocky_mining_to_deep_32px.png")
const LIBRARY := preload("res://assets/props/levant_city/akademiya_grand_library.png")
const TABLE := preload("res://assets/minigames/mineral_inspection/levant_akademiya_workbench.png")
const FESTIVAL := preload("res://assets/backgrounds/zhong_hua_harbor/festival_harbor_night.png")
const MITRO_ARRIVAL := preload("res://assets/backgrounds/chasm/mitro_arrival.png")
const MITRO_VANISHING := preload("res://assets/backgrounds/chasm/mitro_vanishing.png")
const ALUCA := preload("res://assets/characters/aluca/portraits/neutral.png")
const LUNA := preload("res://assets/characters/luna/portraits/happy.png")
const YIXIAO := preload("res://assets/characters/yixiao/portraits/happy.png")
const GYOU_LI := preload("res://assets/characters/gyou_li/portraits/upset.png")
const LANTERN := preload("res://assets/ui/main_menu/lantern.png")

const ENDINGS := {
	1: [
		["STORY_FRAME_01_TITLE", "STORY_FRAME_01_NARRATION", "competition", [YIXIAO, GYOU_LI]],
		["STORY_FRAME_02_TITLE", "STORY_FRAME_02_NARRATION", "festival", [ALUCA, YIXIAO]],
	],
	2: [
		["STORY_FRAME_03_TITLE", "STORY_FRAME_03_NARRATION", "competition", [YIXIAO, GYOU_LI]],
		["STORY_FRAME_04_TITLE", "STORY_FRAME_04_NARRATION", "library", [YIXIAO, GYOU_LI]],
	],
	3: [
		["STORY_FRAME_05_TITLE", "STORY_FRAME_05_NARRATION", "lanterns", [YIXIAO, LUNA]],
		["STORY_FRAME_06_TITLE", "STORY_FRAME_06_NARRATION", "festival", [YIXIAO, LUNA]],
	],
	4: [
		["STORY_FRAME_07_TITLE", "STORY_FRAME_07_NARRATION", "competition", [ALUCA, YIXIAO]],
		["STORY_FRAME_08_TITLE", "STORY_FRAME_08_NARRATION", "library", [LUNA, YIXIAO]],
	],
}

@onready var art: Control = $Screen/Art
@onready var title: Label = $Screen/Caption/Title
@onready var narration: Label = $Screen/Caption/Narration
@onready var next: Button = $Screen/Caption/Next

var _frames: Array
var _index := 0


func play_victory() -> void:
	_play([
		["STORY_FRAME_09_TITLE", "STORY_FRAME_09_NARRATION", "vanishing", []],
		["STORY_FRAME_10_TITLE", "STORY_FRAME_10_NARRATION", "jade", []],
	])


func play_approach() -> void:
	_play([
		["STORY_FRAME_11_TITLE", "STORY_FRAME_11_NARRATION", "arrival", []],
	])


func play_ending(ending: int) -> void:
	_play(ENDINGS[ending])


func _play(frames: Array) -> void:
	_frames = frames
	next.pressed.connect(_advance)
	_render_frame()
	next.grab_focus()


func _advance() -> void:
	_index += 1
	if _index >= _frames.size():
		hide()
		finished.emit()
		queue_free()
		return
	_render_frame()


func _render_frame() -> void:
	for layer in art.get_children():
		art.remove_child(layer)
		layer.queue_free()
	var frame: Array = _frames[_index]
	title.text = tr(frame[0])
	narration.text = tr(frame[1])
	if frame[2] == "arrival":
		next.text = tr("STORY_START_FIGHT")
	else:
		next.text = tr("STORY_FINISH") if _index == _frames.size() - 1 else tr("UI_CONTINUE")
	match frame[2]:
		"arrival":
			_picture(MITRO_ARRIVAL, Vector2.ZERO, Vector2.ONE)
		"vanishing":
			_picture(MITRO_VANISHING, Vector2.ZERO, Vector2.ONE)
		"festival":
			_picture(FESTIVAL, Vector2.ZERO, Vector2.ONE, true)
		"competition":
			_picture(TABLE, Vector2.ZERO, Vector2.ONE, true)
		"library":
			_picture(LIBRARY, Vector2(0.04, 0.02), Vector2(0.96, 0.98))
		"lanterns":
			_picture(LIBRARY, Vector2(0.04, 0.02), Vector2(0.96, 0.98))
			for x: float in [0.12, 0.43, 0.73]:
				_picture(LANTERN, Vector2(x, 0.02), Vector2(x + 0.15, 0.32))
		_:
			var rock := AtlasTexture.new()
			rock.atlas = MINE
			rock.region = Rect2(320, 192, 32, 32)
			var backdrop := _picture(rock, Vector2.ZERO, Vector2.ONE)
			backdrop.stretch_mode = TextureRect.STRETCH_TILE
			backdrop.modulate = Color(0.40, 0.53, 0.49)
			if frame[2] == "jade":
				var jade := Polygon2D.new()
				jade.polygon = PackedVector2Array([Vector2(-72, 35), Vector2(-47, -45), Vector2(10, -74), Vector2(63, -36), Vector2(79, 23), Vector2(10, 63)])
				jade.color = Color("#57dca1")
				jade.position = art.size * 0.5
				art.add_child(jade)
				var facet := Polygon2D.new()
				facet.polygon = PackedVector2Array([Vector2(-47, -45), Vector2(10, -74), Vector2(24, -11), Vector2(-72, 35)])
				facet.color = Color("#b5ffe0")
				jade.add_child(facet)
	for i in range(frame[3].size()):
		var left := 0.07 + 0.48 * i
		var portrait := _picture(frame[3][i], Vector2(left, 0.04), Vector2(left + 0.38, 1.0))
		portrait.modulate.a = 0.0
		var tween := create_tween()
		tween.tween_property(portrait, "modulate:a", 1.0, 0.4)


func _picture(texture: Texture2D, top_left: Vector2, bottom_right: Vector2, cover := false) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(picture)
	picture.anchor_left = top_left.x
	picture.anchor_top = top_left.y
	picture.anchor_right = bottom_right.x
	picture.anchor_bottom = bottom_right.y
	return picture
