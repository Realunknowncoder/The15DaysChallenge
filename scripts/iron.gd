extends StaticBody2D

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D 

var mouse_hovering = false
var health = 7.0
var is_broken = false
var wobble_tween: Tween

func _process(delta):
	var break_cost = 20
	
	if not is_broken and mouse_hovering and Input.is_action_just_pressed("clicked"):
		if (global.tool == "pickaxe" or global.tool == "megatool") and global.energy >= break_cost:
			health -= global.miningspeed 
			$"BowAndArrowShot–#31766764176083".play()
			$CPUParticles2D.emitting = true
			wobble()
			
			if health <= 0:
				global.energy -= break_cost
				is_broken = true
				animated_sprite_2d.play("broken")
				$"the shape".disabled = true
				global.iron += 1

				

func wobble():
	if wobble_tween:
		wobble_tween.kill()
	
	var speed_scale = clamp(1.0 / global.miningspeed, 0.2, 1.0)
	var step_time = 0.05 * speed_scale
	
	wobble_tween = create_tween()
	wobble_tween.tween_property(animated_sprite_2d, "rotation_degrees", 8.0, step_time)
	wobble_tween.tween_property(animated_sprite_2d, "rotation_degrees", -8.0, step_time)
	wobble_tween.tween_property(animated_sprite_2d, "rotation_degrees", 4.0, step_time)
	wobble_tween.tween_property(animated_sprite_2d, "rotation_degrees", 0.0, step_time)

func _on_area_2d_body_entered(body: CharacterBody2D):
	mouse_hovering = true

func _on_area_2d_body_exited(body: CharacterBody2D):
	mouse_hovering = false
