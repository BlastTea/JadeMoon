extends Control

signal finished(polished: bool)

const FACETS := [
	[Vector2(-165, -33), Vector2(-83, -116), Vector2(-50, -28), Vector2(-107, 22)],
	[Vector2(-83, -116), Vector2(25, -138), Vector2(57, -38), Vector2(-50, -28)],
	[Vector2(25, -138), Vector2(130, -87), Vector2(166, 0), Vector2(57, -38)],
	[Vector2(-107, 22), Vector2(-50, -28), Vector2(57, -38), Vector2(44, 66), Vector2(-59, 93)],
	[Vector2(57, -38), Vector2(166, 0), Vector2(96, 83), Vector2(44, 66)],
]
const JADE_COLORS := [
	Color("#76d9a9"), Color("#b4efd0"), Color("#3da985"), Color("#58c397"), Color("#2a8b72"),
]
const RUB_PER_FACET := 115.0

@onready var surface: Control = $Surface
@onready var progress: ProgressBar = $Header/Progress
@onready var instruction: Label = $Header/Instruction
@onready var done: Button = $Footer/Done

var _rub := PackedFloat32Array([0, 0, 0, 0, 0])
var _cloth := Vector2(0, 115)
var _mouse_drag := false
var _complete := false
var _finishing := false


func _ready() -> void:
	surface.draw.connect(_draw_surface)
	surface.gui_input.connect(_on_surface_input)
	done.pressed.connect(_finish.bind(true))
	$Footer/Back.pressed.connect(_finish.bind(false))


func _process(delta: float) -> void:
	if _complete:
		return
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction != Vector2.ZERO:
		var target := _cloth + direction * 250.0 * delta
		_rub_to(Vector2(clampf(target.x, -205.0, 205.0), clampf(target.y, -155.0, 135.0)))


func _on_surface_input(event: InputEvent) -> void:
	if _complete:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_drag = event.pressed
		if _mouse_drag:
			_cloth = event.position - surface.size * 0.5
			surface.queue_redraw()
	elif event is InputEventMouseMotion and _mouse_drag:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_rub_to(event.position - surface.size * 0.5)
		else:
			_mouse_drag = false


func _rub_to(target: Vector2) -> void:
	var distance := _cloth.distance_to(target)
	var steps := maxi(1, ceili(distance / 7.0))
	for step in range(steps):
		var point := _cloth.lerp(target, (step + 0.5) / steps)
		for i in range(FACETS.size()):
			if Geometry2D.is_point_in_polygon(point, PackedVector2Array(FACETS[i])):
				_rub[i] = minf(RUB_PER_FACET, _rub[i] + distance / steps)
				break
	_cloth = target
	var total := 0.0
	for amount in _rub:
		total += amount
	progress.value = total / (FACETS.size() * RUB_PER_FACET) * 100.0
	if is_equal_approx(total, FACETS.size() * RUB_PER_FACET):
		_complete = true
		instruction.text = "Giok sudah bersih. Serat dan kilapnya terlihat jelas."
		done.disabled = false
		done.grab_focus()
	surface.queue_redraw()


func _draw_surface() -> void:
	var center := surface.size * 0.5
	surface.draw_set_transform(center)
	surface.draw_circle(Vector2.ZERO, 188.0, Color(0.06, 0.10, 0.09, 0.84))
	for i in range(FACETS.size()):
		var points := PackedVector2Array(FACETS[i])
		var brightness := _rub[i] / RUB_PER_FACET
		var jade_color: Color = JADE_COLORS[i]
		surface.draw_colored_polygon(points, Color("#5b5843").lerp(jade_color, brightness))
		points.append(points[0])
		surface.draw_polyline(points, Color("#283e35"), 2.0, true)
	if _complete:
		surface.draw_line(Vector2(-75, -79), Vector2(-38, -100), Color("#edfff3"), 4.0, true)
		surface.draw_line(Vector2(74, -94), Vector2(104, -77), Color("#edfff3"), 3.0, true)
	else:
		surface.draw_set_transform(center + _cloth, -0.20)
		surface.draw_rect(Rect2(-26, -16, 52, 32), Color("#eee3c7"))
		surface.draw_rect(Rect2(-24, -14, 48, 28), Color("#b48769"), false, 2.0)
		surface.draw_line(Vector2(-20, 9), Vector2(20, 9), Color("#b48769"), 2.0)


func _finish(polished: bool) -> void:
	if _finishing:
		return
	_finishing = true
	hide()
	finished.emit(polished or _complete)
	queue_free()
