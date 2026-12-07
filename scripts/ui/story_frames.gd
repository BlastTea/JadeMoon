extends CanvasLayer

signal finished

const MINE := preload("res://assets/tilesets/chasm/rocky_mining_to_deep_32px.png")
const LIBRARY := preload("res://assets/props/levant_city/akademiya_grand_library.png")
const TABLE := preload("res://assets/minigames/mineral_inspection/levant_akademiya_workbench.png")
const FESTIVAL := preload("res://assets/backgrounds/zhong_hua_harbor/festival_harbor_night.png")
const GILANG := preload("res://features/chasm/phase_two/assets/mc/Mr G (idle) 1.png")
const MITRO := preload("res://features/chasm/phase_two/assets/boss/stage2/phase2_128.png")
const ALUCA := preload("res://assets/characters/aluca/portraits/neutral.png")
const LUNA := preload("res://assets/characters/luna/portraits/happy.png")
const YIXIAO := preload("res://assets/characters/yixiao/portraits/happy.png")
const GYOU_LI := preload("res://assets/characters/gyou_li/portraits/upset.png")
const LANTERN := preload("res://assets/ui/main_menu/lantern.png")

const ENDINGS := {
	1: [
		["Lomba Mineral JadeMoon", "Di meja lomba, Luna melihat Gyou-Li menukar sampel. Yixiao membuka catatannya dan menunjukkan perbedaan pada label spesimen.", "competition", [YIXIAO, GYOU_LI]],
		["Juara Lomba Mineral", "Panitia memeriksa sampel asli, mendiskualifikasi Gyou-Li, dan menetapkan tim Yixiao sebagai juara. Mereka membagi Bao dan Tianbi, sementara batu langka menjadi awal penelitian baru Yixiao.", "festival", [ALUCA, YIXIAO]],
	],
	2: [
		["Pengakuan Gyou-Li", "Catatan tim membuktikan pertukaran sampel. Setelah panitia menetapkan tim Yixiao sebagai pemenang, Gyou-Li mengakui perbuatannya dan menerima keputusan panitia.", "competition", [YIXIAO, GYOU_LI]],
		["Batu untuk Sang Guru", "Tim menolak hadiah uang. Dengan izin panitia, Yixiao menyerahkan batu langka kepada Gyou-Li. Ia pulang dengan hubungan yang mulai pulih.", "library", [YIXIAO, GYOU_LI]],
	],
	3: [
		["Persiapan Lantern Rite", "Yixiao menghabiskan sore bersama warga, menyiapkan lentera dan membantu memasangnya sebelum perayaan dimulai.", "lanterns", [YIXIAO, LUNA]],
		["Lentera Perayaan", "Malam itu, Aluca dan Luna menemani Yixiao melihat lentera menyala. Ia menemukan cara lain untuk ikut merayakan hasil belajarnya.", "festival", [YIXIAO, LUNA]],
	],
	4: [
		["Kembali ke Meja Belajar", "Aluca dan Luna tetap menemani Yixiao. Mereka membandingkan spesimen, saling memeriksa catatan, dan memperbaiki kesimpulan bersama.", "competition", [ALUCA, YIXIAO]],
		["Belajar Bersama di Levant", "Saat latihan berakhir, Yixiao menutup buku dengan puas. Ia sudah berani mempercayai pengamatannya dan tahu cara memeriksanya lagi.", "library", [LUNA, YIXIAO]],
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
		["Sesudah Pertarungan", "Serangan terakhir Gilang memecah pelindung giok Mitro. Cahaya hijau memenuhi lorong.", "vanishing", [GILANG, MITRO]],
		["Yang Tertinggal", "Saat cahaya surut, Mitro dan Gilang sudah menghilang. Di lantai, satu pecahan giok masih berkilau.", "jade", []],
	])


func play_approach() -> void:
	_play([
		["Lorong Giok", "Gilang melangkah ke arena. Mitro bangkit dari balik bongkahan giok dan menutup jalan menuju batu yang mereka cari.", "mine", [GILANG, MITRO]],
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
	title.text = frame[0]
	narration.text = frame[1]
	next.text = "Selesai" if _index == _frames.size() - 1 else "Lanjut"
	match frame[2]:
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
		var shadow := Color(0.75, 0.9, 0.83) if frame[2] in ["mine", "vanishing"] else Color.WHITE
		portrait.modulate = Color(shadow, 0.0)
		var tween := create_tween()
		tween.tween_property(portrait, "modulate", shadow, 0.4)
		if frame[2] == "vanishing":
			tween.tween_property(portrait, "modulate:a", 0.0, 1.2).set_delay(0.35)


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
