extends Node

@onready var label_wood = $wood/wood
@onready var label_rock = $rock/rock
@onready var label_iron = $iron/iron
@onready var label_egg = $egg/egg
@onready var label_fruit = $fruit/fruit
@onready var label_money = $AnimatedSprite2D/money

func _ready():
	pass

func _process(delta):
	label_wood.text  = str(global.wood)
	label_rock.text  = str(global.rock)
	label_iron.text  = str(global.iron)
	label_egg.text   = str(global.egg)
	label_fruit.text = str(global.fruit)
	label_money.text = str(global.money)


func _on_button_2_pressed():
	get_tree().change_scene_to_file("res://nodes/island.tscn")
