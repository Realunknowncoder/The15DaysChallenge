extends CharacterBody2D

@export var grid_size := Vector2i(20, 10)

@onready var tilemap := $"../island" as TileMap
@onready var anim := $AnimatedSprite2D

var ray: RayCast2D
var origin_cell: Vector2i
var current_cell: Vector2i
var target_position: Vector2
var is_moving := false
var last_dir := Vector2i.DOWN

func _ready() -> void:
	if not tilemap:
		return

	ray = find_child("*", true, false) as RayCast2D
	for child in find_children("*", "RayCast2D", true, false):
		ray = child as RayCast2D
		break

	if ray:
		ray.position = Vector2.ZERO
		ray.enabled = true

	origin_cell = tilemap.get_used_rect().position

	var start_cell: Vector2i = tilemap.local_to_map(tilemap.to_local(global_position))
	start_cell.x = clampi(start_cell.x, origin_cell.x, origin_cell.x + grid_size.x - 1)
	start_cell.y = clampi(start_cell.y, origin_cell.y, origin_cell.y + grid_size.y - 1)

	current_cell = start_cell
	target_position = tilemap.to_global(tilemap.map_to_local(current_cell))
	global_position = target_position

	update_animation()

func _physics_process(delta: float) -> void:
	if not tilemap:
		return

	var move_speed = global.speed

	if is_moving:
		global_position = global_position.move_toward(target_position, move_speed * delta)

		if global_position.distance_to(target_position) < 0.5:
			global_position = target_position
			is_moving = false
			try_move(true)
			if not is_moving:
				update_animation()
	else:
		try_move(false)

func try_move(continuing: bool) -> void:
	var dir := Vector2i.ZERO
	if Input.is_action_pressed("right"):
		dir.x = 1
	elif Input.is_action_pressed("left"):
		dir.x = -1
	elif Input.is_action_pressed("down "):
		dir.y = 1
	elif Input.is_action_pressed("up"):
		dir.y = -1

	if dir != Vector2i.ZERO:
		var dir_changed := (dir != last_dir)
		last_dir = dir

		var next_cell: Vector2i = current_cell + dir
		var within_x: bool = next_cell.x >= origin_cell.x and next_cell.x < origin_cell.x + grid_size.x
		var within_y: bool = next_cell.y >= origin_cell.y and next_cell.y < origin_cell.y + grid_size.y

		var is_blocked := false
		if ray:
			var tile_size := Vector2(tilemap.tile_set.tile_size)
			ray.target_position = Vector2(dir) * tile_size
			ray.force_raycast_update()
			is_blocked = ray.is_colliding()

		if within_x and within_y and not is_blocked:
			current_cell = next_cell
			target_position = tilemap.to_global(tilemap.map_to_local(current_cell))
			is_moving = true
			if not continuing or dir_changed:
				update_animation()
		else:
			is_moving = false
			update_animation()

func update_animation() -> void:
	var state := "walk" if is_moving else "idle"

	if last_dir == Vector2i.DOWN:
		anim.flip_h = false
		anim.play(state + "-down")
	elif last_dir == Vector2i.UP:
		anim.flip_h = false
		anim.play(state + "-up")
	elif last_dir == Vector2i.RIGHT:
		anim.flip_h = false
		anim.play(state + "-right")
	elif last_dir == Vector2i.LEFT:
		anim.flip_h = true
		anim.play(state + "-right")
