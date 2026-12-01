extends Sprite2D

@export var bob_height: float = 2.0
@export_range(0.1, 20.0, 0.1) var bob_period: float = 3.5

var _base_y: float
var _phase: float = 0.0

func _ready() -> void:
	_base_y = position.y

func _process(delta: float) -> void:
	_phase = fmod(_phase + TAU * delta / bob_period, TAU)
	position.y = _base_y + sin(_phase) * bob_height
