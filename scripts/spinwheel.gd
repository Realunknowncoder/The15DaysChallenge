extends Node2D

@onready var wheel = $Wheel
@onready var pointer_area: Area2D = $Pointer/Area2D

@export var move_up_amount: float = 20.0
@export var spin_speed: float = 5.0

var pickaxe_rotation = 269.7
var axe_rotation = 85.3
var sword_rotation = 180.0
var megatool_rotation = 0.0

var is_spinning: bool = false
var move_up: bool = false
var target_rotation: float = 0.0
var target_y: float = 0.0
var winning_tool: String = ""
var valid_tools: Array[String] = ["pickaxe", "axe", "sword", "megatool"]

func _ready() -> void:
	randomize()
	spin_wheel()

func spin_wheel() -> void:
	move_up = false
	winning_tool = valid_tools.pick_random()
	
	var tool_rot: float = 0.0
	match winning_tool:
		"pickaxe":
			tool_rot = pickaxe_rotation
		"axe":
			tool_rot = axe_rotation
		"sword":
			tool_rot = sword_rotation
		"megatool":
			tool_rot = megatool_rotation
	
	var current_mod = fposmod(wheel.rotation_degrees, 360.0)
	var angle_diff = fposmod(tool_rot - current_mod, 360.0)
	var extra_spins = randi_range(3, 5) * 360.0
	
	target_rotation = wheel.rotation_degrees + angle_diff + extra_spins
	is_spinning = true

func _process(delta: float) -> void:
	if is_spinning:
		wheel.rotation_degrees = lerp(wheel.rotation_degrees, target_rotation, spin_speed * delta)
		if abs(wheel.rotation_degrees - target_rotation) < 0.5:
			wheel.rotation_degrees = target_rotation
			is_spinning = false
			target_y = wheel.position.y - move_up_amount
			move_up = true
			on_spin_finished()
	elif move_up:
		wheel.position.y = lerp(wheel.position.y, target_y, spin_speed * delta)

func on_spin_finished() -> void:
	global.tool = winning_tool
	await get_tree().create_timer(0.8).timeout
	get_tree().change_scene_to_file("res://nodes/island.tscn")
