extends RefCounted

const CELL_SIZE := 16.0
const TARGET_SEARCH_RADIUS := 4

var _grid := AStarGrid2D.new()


func build(ground: TileMapLayer, player: AlucaPlayer) -> void:
	var used := ground.get_used_rect()
	var tile_size := Vector2(ground.tile_set.tile_size)
	var top_left := ground.to_global(ground.map_to_local(used.position) - tile_size * 0.5)
	var bottom_right := ground.to_global(ground.map_to_local(used.end) - tile_size * 0.5)
	var start := _cell(top_left)
	var end := Vector2i((bottom_right / CELL_SIZE).ceil())
	_grid.region = Rect2i(start, end - start)
	_grid.cell_size = Vector2.ONE * CELL_SIZE
	_grid.offset = Vector2.ONE * CELL_SIZE * 0.5
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_grid.update()

	var footprint := RectangleShape2D.new()
	footprint.size = Vector2(18.0, CELL_SIZE)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = footprint
	query.collision_mask = player.collision_mask
	query.exclude = [player.get_rid()]
	var space := ground.get_world_2d().direct_space_state
	for y in range(start.y, end.y):
		for x in range(start.x, end.x):
			var id := Vector2i(x, y)
			var point := _grid.get_point_position(id)
			var tile := ground.local_to_map(ground.to_local(point))
			query.transform = Transform2D(0.0, point)
			var blocked := ground.get_cell_source_id(tile) == -1 or not space.intersect_shape(query, 1).is_empty()
			_grid.set_point_solid(id, blocked)


func find_route(origin: Vector2, destination: Vector2, interaction_bounds: Rect2) -> PackedVector2Array:
	var starts := _nearby_cells(origin, 1)
	if starts.is_empty():
		return PackedVector2Array()
	var goals := _nearby_cells(destination, TARGET_SEARCH_RADIUS)
	for goal in goals:
		if interaction_bounds.has_area() and not interaction_bounds.has_point(_grid.get_point_position(goal)):
			continue
		var route := _grid.get_point_path(starts[0], goal)
		if not route.is_empty():
			return route
	return PackedVector2Array()


func _nearby_cells(point: Vector2, radius: int) -> Array[Vector2i]:
	var center := _cell(point)
	var cells: Array[Vector2i] = []
	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			var id := Vector2i(x, y)
			if _grid.is_in_boundsv(id) and not _grid.is_point_solid(id):
				cells.append(id)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return point.distance_squared_to(_grid.get_point_position(a)) < point.distance_squared_to(_grid.get_point_position(b))
	)
	return cells


func _cell(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL_SIZE).floor())
