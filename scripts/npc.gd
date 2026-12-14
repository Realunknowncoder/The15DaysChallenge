extends StaticBody2D

var is_near = false




func _process(delta):
	if Input.is_action_just_pressed("out") and is_near == true:
		%dialogue.visible=true



func _on_area_2d_body_entered(body : CharacterBody2D):
	$Label.visible=true
	is_near=true


func _on_area_2d_body_exited(body):
	$Label.visible=false
	is_near=false
