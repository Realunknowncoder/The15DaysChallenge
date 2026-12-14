extends Node

@onready var texture_progress_bar = $TextureProgressBar

var energy: float = 0
var speed: float = 120.0
var miningspeed: int = 1
var reach: int = 1
var tool
var money: int = 0
var wood: int = 0
var rock: int = 0
var iron: int = 0
var egg: int = 0
var fruit: int = 0
var ui_opened = false
var current_day =1

func _ready():
	pass

func _process(delta):
	if texture_progress_bar:
		texture_progress_bar.value = energy 
	if Input.is_action_just_pressed("eat") and egg >0 and energy<100:
		energy+=50
		egg-=1
	if Input.is_action_just_pressed("eat_mush") and fruit >0 and energy<100:
		energy+=25
		fruit-=1
	if energy>100:
		energy=100
