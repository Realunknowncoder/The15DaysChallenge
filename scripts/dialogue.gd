extends Node2D

@onready var talk = $countinue
@onready var yes_button =$yes2 

var dialogues = [
	"Well, well, well, look who we've got here.",
	"Do you think that you have a great survival instinct?",
	"You just came across the perfect opportunity to prove it.",
	"You will be living on a private island, where you will be asked to survive for 15 days.",
	"But there is a catch.",
	"Every day, you will spin a wheel that will determine the only tool you can use for that day.",
	"Do you think you are up for the challenge?"
]

var current_line = 0

func _ready():
	talk.text = dialogues[current_line]
	yes_button.visible = false

func _process(delta):
	if Input.is_action_just_pressed("space"):
		current_line += 1
		if current_line < dialogues.size():
			talk.text = dialogues[current_line]
			
			if current_line == dialogues.size() - 1:
				yes_button.visible = true


func _on_button_2_pressed():
	get_tree().change_scene_to_file("res://nodes/wheel.tscn")
