extends Node2D




func _on_texture_button_pressed():
	get_tree().change_scene_to_file("res://nodes/village.tscn")


func _on_texture_button_2_pressed():
	get_tree().change_scene_to_file("res://nodes/license.tscn")


func _on_button_pressed():
	get_tree().change_scene_to_file("res://nodes/license.tscn")


func _on_button_2_pressed():
	get_tree().change_scene_to_file("res://nodes/instructions.tscn")
