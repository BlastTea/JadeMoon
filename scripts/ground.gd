extends TileMapLayer

@export var target: Node2D

@export var chunk_size: int = 32
@export var load_radius: int = 2

@export var source_id: int = 0
@export var grass_tile: Vector2i = Vector2i(0, 0)

@export var world_seed: int = 69420
@export_range(1, 16) var atlas_columns: int = 4
@export_range(1, 16) var atlas_rows: int = 4

var loaded_chunks: Dictionary = {}
var current_chunk := Vector2i(999999, 999999)

func _process(_delta: float) -> void:
	if target == null:
		return

	var new_chunk := world_to_chunk(target.global_position)

	if new_chunk != current_chunk:
		current_chunk = new_chunk
		update_chunks()

func world_to_chunk(world_position: Vector2) -> Vector2i:
	var cell := local_to_map(to_local(world_position))

	return Vector2i(
		floori(float(cell.x) / chunk_size),
		floori(float(cell.y) / chunk_size)
	)

func update_chunks() -> void:
	var required_chunks: Dictionary = {}

	for y in range(
		current_chunk.y - load_radius,
		current_chunk.y + load_radius + 1
	):
		for x in range(
			current_chunk.x - load_radius,
			current_chunk.x + load_radius + 1
		):
			var chunk := Vector2i(x, y)

			required_chunks[chunk] = true

			if not loaded_chunks.has(chunk):
				generate_chunk(chunk)

	var chunks_to_remove: Array[Vector2i] = []

	for chunk: Vector2i in loaded_chunks:
		if not required_chunks.has(chunk):
			chunks_to_remove.append(chunk)

	for chunk in chunks_to_remove:
		unload_chunk(chunk)

func generate_chunk(chunk: Vector2i) -> void:
	var start_x := chunk.x * chunk_size
	var start_y := chunk.y * chunk_size

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(
		chunk.x,
		chunk.y,
		world_seed
	))

	for y in range(chunk_size):
		for x in range(chunk_size):
			var cell := Vector2i(
				start_x + x,
				start_y + y
			)

			var random_tile := Vector2i(
				rng.randi_range(0, atlas_columns - 1),
				rng.randi_range(0, atlas_rows - 1)
			)

			set_cell(
				cell,
				source_id,
				random_tile
			)

	loaded_chunks[chunk] = true

func unload_chunk(chunk: Vector2i) -> void:
	var start_x := chunk.x * chunk_size
	var start_y := chunk.y * chunk_size

	for y in range(chunk_size):
		for x in range(chunk_size):
			var cell := Vector2i(
				start_x + x,
				start_y + y
			)

			erase_cell(cell)

	loaded_chunks.erase(chunk)
