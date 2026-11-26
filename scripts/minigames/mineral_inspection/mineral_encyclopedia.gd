class_name MineralEncyclopedia
extends Node2D

@export_range(0.05, 0.30, 0.01)
var page_edge_ratio: float = 0.14

@onready var book_sprite: Sprite2D = $BookSprite

@onready var left_title: Label = $LeftTitle
@onready var left_description: RichTextLabel = $LeftDescription

@onready var right_title: Label = $RightTitle
@onready var right_description: RichTextLabel = $RightDescription

@onready var prev_hint: Label = $PrevHint
@onready var next_hint: Label = $NextHint

const SPREADS = [
	{
		"left_title": "Mineral Encyclopedia",
		"left_description":
			"Within these pages lies a collection of "
			+ "knowledge gathered from the study of "
			+ "minerals throughout the world.\n\n"
			+ "Each mineral possesses unique properties. "
			+ "Color, hardness, luster, crystal structure, "
			+ "and reactions to different tests may all "
			+ "provide valuable clues.",
		"right_title": "Introduction",
		"right_description":
			"Appearances alone can be deceiving. "
			+ "Two minerals may share the same color "
			+ "and transparency while possessing "
			+ "entirely different physical properties.\n\n"
			+ "A careful researcher must observe, "
			+ "experiment, and compare the results "
			+ "before reaching a conclusion."
	},
	{
		"left_title": "Quartz",
		"left_description":
			"Quartz appears in many colors, ranging "
			+ "from colorless and white to purple, "
			+ "pink, yellow, and smoky brown. It has "
			+ "a glass-like luster and often forms "
			+ "six-sided crystals.\n\n"
			+ "With a Mohs hardness of 7, Quarts can "
			+ "scratch ordinary glass. Most specimens "
			+ "show no visible flourescence under UV "
			+ "light, though some may glow faintly. "
			+ "On a streak plate, Quarts generally "
			+ "scratches the porcelain rather than "
			+ "leaving a powder streak.",
		"right_title": "Calcite",
		"right_description":
			"Calcite is commonly white or colorless, "
			+ "but may also appear yellow, orange, "
			+ "pink, green, or brown. Its glass-like "
			+ "luster can resemble Quarts.\n\n"
			+ "With a Mohs hardness of only 3, Calcite "
			+ "cannot scratch ordinary glass. "
			+ "It has perfect rhombohedral cleavage "
			+ "and leaves a white streak on suitable "
			+ "porcelain plates.\n\n"
			+ "Some specimens flouresce under UV "
			+ "light, producing orange-red, pink, "
			+ "blue, or other colors."
	}
]

var current_spread: int = 0

func _ready() -> void:
	# Prevent text controls from blocking mouse input.
	for element in [
		left_title,
		left_description,
		right_title,
		right_description,
		prev_hint,
		next_hint
	]:
		element.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_update_pages()

func _process(_delta: float) -> void:
	_update_hover_hints()

# =================================================
# PAGE INTERACTION
# =================================================

func handle_page_click(world_point: Vector2) -> bool:
	var side := _get_page_side(world_point)

	if side == -1 and current_spread > 0:
		current_spread -= 1
		_update_pages()
		return true

	if side == 1 and current_spread < SPREADS.size() - 1:
		current_spread += 1
		_update_pages()
		return true

	return false

# =================================================
# PAGE HIT DETECTION
# =================================================

func _get_page_side(world_point: Vector2) -> int:
	if book_sprite.texture == null:
		return 0

	var local_point := book_sprite.to_local(world_point)
	var rect := book_sprite.get_rect()

	if not rect.has_point(local_point):
		return 0

	var edge_width := rect.size.x * page_edge_ratio

	if local_point.x <= rect.position.x + edge_width:
		return -1

	if local_point.x >= rect.end.x - edge_width:
		return 1

	return 0

# =================================================
# PAGE CONTENT
# =================================================

func _update_pages() -> void:
	var spread: Dictionary = SPREADS[current_spread]

	left_title.text = str(spread["left_title"])
	left_description.text = str(spread["left_description"])

	right_title.text = str(spread["right_title"])
	right_description.text = str(spread["right_description"])

	_update_hover_hints()

# =================================================
# HOVER INDICATORS
# =================================================

func _update_hover_hints() -> void:
	var side := _get_page_side(get_global_mouse_position())

	prev_hint.visible = (side == -1 and current_spread > 0)

	next_hint.visible = (side == 1 and current_spread < SPREADS.size() - 1)
