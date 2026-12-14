extends Panel

var mouse_in_zone = false

func _ready():
	visible = false
	global.ui_opened = false

func _process(delta):
	if mouse_in_zone and Input.is_action_just_pressed("clicked") and global.ui_opened == false:
		visible = true
		global.ui_opened = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
	elif visible and Input.is_action_just_pressed("out"):
		visible = false
		global.ui_opened = false
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		var focused = get_viewport().gui_get_focus_owner()
		if focused:
			focused.release_focus()

func _on_shop_body_entered(body):
	mouse_in_zone = true

func _on_shop_body_exited(body):
	mouse_in_zone = false

func _on_wood_pressed():
	if global.money >= 10:
		global.wood += 10
		global.money -= 10

func _on_rock_pressed():
	if global.money >= 10:
		global.rock += 5
		global.money -= 10

func _on_iron_pressed():
	if global.money >= 10:
		global.iron += 1
		global.money -= 10

func _on_meat_pressed():
	if global.money >= 50:
		global.egg += 1
		global.money -= 50
