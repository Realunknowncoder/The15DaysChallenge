extends Panel

@onready var sell_wood = $buy
@onready var sell_rock = $buy2
@onready var sell_iron = $buy3

func _process(delta):
	if visible and Input.is_action_just_pressed("out"):
		visible = false
		global.ui_opened = false
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _on_wood_pressed():
	if global.wood >= 10:
		global.money += 10
		global.wood -= 10

func _on_rock_pressed():
	if global.rock >= 3:
		global.money += 10
		global.rock -= 3

func _on_iron_pressed():
	if global.iron >= 1:
		global.money += 10
		global.iron -= 1




func _on_buy_4_pressed():
	visible=false
	$"../buy".visible=true
