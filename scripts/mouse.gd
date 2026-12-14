extends CharacterBody2D

@export var sprite_nudge := Vector2.ZERO

@onready var tilemap := $"../island" as TileMap
@onready var player := $"../CharacterBody2D" as Node2D

var valid_cells: Dictionary = {}

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.position = sprite_nudge
			child.offset = Vector2.ZERO
			child.centered = true
			
	if tilemap:
		for layer in range(tilemap.get_layers_count()):
			for cell in tilemap.get_used_cells(layer):
				valid_cells[cell] = true

func _process(_delta: float) -> void:
	if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		return
		
	if Input.is_action_pressed("clicked"):
		$AnimatedSprite2D.play("pressed")
		$"HeavyWeaponWhoosh,#41766763889384".play()
	else:
		$AnimatedSprite2D.play("normal")

	if not tilemap or not tilemap.tile_set or not player or valid_cells.is_empty():
		return
	
	var reach: int = maxi(0, int(global.reach))
	
	var player_cell: Vector2i = tilemap.local_to_map(tilemap.to_local(player.global_position))
	var hovered_cell: Vector2i = tilemap.local_to_map(tilemap.get_local_mouse_position())
	
	var target_cell := Vector2i(
		clampi(hovered_cell.x, player_cell.x - reach, player_cell.x + reach),
		clampi(hovered_cell.y, player_cell.y - reach, player_cell.y + reach)
	)
	
	if not valid_cells.has(target_cell):
		var best_dist := INF
		for dx in range(-reach, reach + 1):
			for dy in range(-reach, reach + 1):
				var candidate := player_cell + Vector2i(dx, dy)
				if valid_cells.has(candidate):
					var d: float = Vector2(candidate).distance_squared_to(Vector2(hovered_cell))
					if d < best_dist:
						best_dist = d
						target_cell = candidate
	
	global_position = tilemap.to_global(tilemap.map_to_local(target_cell))
