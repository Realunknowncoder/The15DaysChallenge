extends CharacterBody2D

@export var speed := 40.0
@export var running_speed := 110.0
@export var grid_size := Vector2i(20, 10)

@onready var tilemap := $"../island" as TileMap
@onready var sprite := $AnimatedSprite2D
@onready var left_ray := $left
@onready var right_ray := $right
@onready var down_ray := $down
@onready var up_ray := $up
@onready var hitbox_area := $Area2D

var origin_cell: Vector2i
var current_cell: Vector2i
var target_position: Vector2
var is_moving := false
var last_dir := Vector2i.DOWN
var tool
var health := 2
var is_running_away := false
var is_dead := false
var wander_timer := 0.0
var mouse_hovering := false

func _ready() -> void:
	if not tilemap:
		return
	origin_cell = tilemap.get_used_rect().position
	var start_cell: Vector2i = tilemap.local_to_map(tilemap.to_local(global_position))
	start_cell.x = clampi(start_cell.x, origin_cell.x, origin_cell.x + grid_size.x - 1)
	start_cell.y = clampi(start_cell.y, origin_cell.y, origin_cell.y + grid_size.y - 1)
	current_cell = start_cell
	target_position = tilemap.to_global(tilemap.map_to_local(current_cell))
	global_position = target_position
	setup_raycasts()
	wander_timer = randf_range(1.0, 3.0)
	update_animation()

func setup_raycasts() -> void:
	var cell_a := tilemap.to_global(tilemap.map_to_local(Vector2i(0, 0)))
	var cell_b := tilemap.to_global(tilemap.map_to_local(Vector2i(1, 1)))
	var global_step := (cell_b - cell_a).abs()
	var local_step := global_step / global_scale.abs()


	left_ray.target_position = Vector2(-local_step.x, 0)
	right_ray.target_position = Vector2(local_step.x, 0)
	up_ray.target_position = Vector2(0, -local_step.y)
	down_ray.target_position = Vector2(0, local_step.y)

	for ray: RayCast2D in [left_ray, right_ray, up_ray, down_ray]:
		ray.enabled = true
		ray.collide_with_areas = true
		ray.collide_with_bodies = true
		ray.hit_from_inside = true
		ray.collision_mask = 0xFFFFFFFF
		ray.add_exception(self)
		if hitbox_area:
			ray.add_exception(hitbox_area)

func _physics_process(delta: float) -> void:
	if not tilemap or is_dead:
		return
	tool = global.tool
	var current_speed := running_speed if is_running_away else speed
	if is_moving:
		global_position = global_position.move_toward(target_position, current_speed * delta)
		if global_position.distance_to(target_position) < 0.5:
			global_position = target_position
			is_moving = false
			if is_running_away:
				try_move()
			else:
				wander_timer = randf_range(1.0, 3.5)
	else:
		if is_running_away:
			try_move()
		else:
			wander_timer -= delta
			if wander_timer <= 0.0:
				try_move()
	update_animation()

func update_animation() -> void:
	var prefix := "walk-" if is_moving else "idle-"
	if last_dir == Vector2i.LEFT:
		sprite.flip_h = false
		sprite.play(prefix + "left")
	elif last_dir == Vector2i.RIGHT:
		sprite.flip_h = true
		sprite.play(prefix + "left")
	elif last_dir == Vector2i.UP:
		sprite.flip_h = false
		sprite.play(prefix + "up")
	elif last_dir == Vector2i.DOWN:
		sprite.flip_h = false
		sprite.play(prefix + "down")

func try_move() -> void:
	var dir := choose_direction()
	if dir == Vector2i.ZERO:
		wander_timer = randf_range(1.0, 3.0)
		return
	last_dir = dir
	if can_move_in_dir(dir):
		current_cell += dir
		target_position = tilemap.to_global(tilemap.map_to_local(current_cell))
		is_moving = true
	else:
		wander_timer = randf_range(0.5, 1.5)

func choose_direction() -> Vector2i:
	var dirs: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
	if is_running_away:
		var away := (global_position - get_global_mouse_position()).normalized()
		dirs.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return Vector2(a).dot(away) > Vector2(b).dot(away)
		)
		for d in dirs:
			if can_move_in_dir(d):
				return d
		return Vector2i.ZERO
	else:
		if randf() < 0.3:
			return Vector2i.ZERO
		dirs.shuffle()
		for d in dirs:
			if can_move_in_dir(d):
				return d
		return Vector2i.ZERO

func can_move_in_dir(dir: Vector2i) -> bool:
	var next_cell := current_cell + dir
	var within_x := next_cell.x >= origin_cell.x and next_cell.x < origin_cell.x + grid_size.x
	var within_y := next_cell.y >= origin_cell.y and next_cell.y < origin_cell.y + grid_size.y
	if not (within_x and within_y):

		return false

	var ray: RayCast2D = null
	if dir == Vector2i.LEFT:
		ray = left_ray
	elif dir == Vector2i.RIGHT:
		ray = right_ray
	elif dir == Vector2i.UP:
		ray = up_ray
	elif dir == Vector2i.DOWN:
		ray = down_ray

	if ray:
		ray.force_raycast_update()
		if ray.is_colliding():
			var collider := ray.get_collider()

			return false

	return true

func _input(event: InputEvent) -> void:
	if is_dead:
		return
	if mouse_hovering and event.is_action_pressed("clicked") and global.energy > 19:
		if tool == "megatool" or tool == "sword":
			take_damage()

func take_damage() -> void:
	health -= 1
	if health == 1:
		play_wobble()
		$"DaggerStab–Quick#21766764090266".play()
		is_running_away = true
		if not is_moving:
			try_move()
	elif health <= 0:
		is_dead = true
		global.energy -= 30
		await play_wobble()
		global.egg += 3
		queue_free()

func play_wobble() -> void:
	var base_scale := Vector2(3, 3)
	var tween := create_tween()
	sprite.modulate = Color(1, 0.3, 0.3)
	tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.25)
	tween.tween_property(sprite, "scale", base_scale * Vector2(1.3, 0.7), 0.06)
	tween.parallel().tween_property(sprite, "rotation_degrees", 15.0, 0.06)
	tween.tween_property(sprite, "scale", base_scale * Vector2(0.8, 1.2), 0.06)
	tween.parallel().tween_property(sprite, "rotation_degrees", -15.0, 0.06)
	tween.tween_property(sprite, "scale", base_scale * Vector2(1.1, 0.9), 0.05)
	tween.parallel().tween_property(sprite, "rotation_degrees", 8.0, 0.05)
	tween.tween_property(sprite, "scale", base_scale, 0.05)
	tween.parallel().tween_property(sprite, "rotation_degrees", 0.0, 0.05)
	await tween.finished

func _on_area_2d_body_entered(_body):
	mouse_hovering = true

func _on_area_2d_body_exited(_body):
	mouse_hovering = false
