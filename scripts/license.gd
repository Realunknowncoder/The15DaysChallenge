extends Node2D

func _ready() -> void:
	print("Node ready. Button size: ", $TextureButton2.size, " | Pos: ", $TextureButton2.global_position)
	process_mode = Node.PROCESS_MODE_ALWAYS
	$TextureButton2.process_mode = Node.PROCESS_MODE_ALWAYS
	$TextureButton2.mouse_filter = Control.MOUSE_FILTER_STOP
	$TextureButton2.move_to_front()
	if not $TextureButton2.pressed.is_connected(_on_texture_button_2_pressed):
		$TextureButton2.pressed.connect(_on_texture_button_2_pressed)


func _on_texture_button_2_pressed() -> void:
	get_tree().paused = false
	var err = get_tree().change_scene_to_file("res://nodes/startmenu.tscn")
