@tool
extends Node2D

@export var line_color := Color(1, 1, 1, 0.4):
	set(value):
		line_color = value
		queue_redraw()

@export var line_width := 1.0:
	set(value):
		line_width = value
		queue_redraw()

func _ready() -> void:
	global_transform = Transform2D.IDENTITY 
	z_index = 100
	queue_redraw()

func _draw() -> void:
	var map := get_node_or_null("../island") as TileMap
	if not map or not map.tile_set:
		return
	
	var half_size: Vector2 = (Vector2(map.tile_set.tile_size) * map.global_scale) * 0.5
	
	var cells: Dictionary = {}
	for layer in range(map.get_layers_count()):
		for cell in map.get_used_cells(layer):
			cells[cell] = true
			
	for cell: Vector2i in cells.keys():
		var center: Vector2 = map.to_global(map.map_to_local(cell))
		draw_rect(Rect2(center - half_size, half_size * 2.0), line_color, false, line_width)
