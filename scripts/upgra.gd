extends Panel

var mouse_in_zone = false

func _process(delta):
	if mouse_in_zone and Input.is_action_just_pressed("clicked") and global.ui_opened == false:
		visible = true
		global.ui_opened = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
	elif visible and Input.is_action_just_pressed("out"):
		visible = false
		global.ui_opened = false
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _on_upgrade_body_entered(body):
	mouse_in_zone = true

func _on_upgrade_body_exited(body):
	mouse_in_zone = false

func _on_reach_pressed():
	if global.money >= 150:
		global.reach += 1
		global.money -= 150

func _on_speed_pressed():
	if global.money >= 150:
		global.speed += 50
		global.money -= 150

func _on_minespeed_pressed():
	if global.money >= 150:
		global.miningspeed += 1
		global.money -= 150
