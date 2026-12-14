extends Node2D

@onready var timer: Timer = $Timer
@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var ambience = $"ForestAmbience–Wi#41766769055134"
@onready var energy_bar: ProgressBar = $TextureProgressBar

@export var night_color: Color = Color(0.09, 0.11, 0.25)
@export var sunrise_color: Color = Color(0.95, 0.55, 0.45)
@export var day_color: Color = Color(1.0, 1.0, 1.0)
@export var sunset_color: Color = Color(0.9, 0.4, 0.3)
@export var skip_duration: float = 1.0

var is_skipping := false
var skip_time_left := 0.0
var skip_start_left := 0.0

func _ready():
	global.energy = 100
	
	if timer:
		timer.one_shot = false
		if timer.is_stopped():
			timer.start()
			
	if ambience and ambience.finished:
		ambience.play()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("skip") and not is_skipping and timer:
		is_skipping = true
		skip_start_left = timer.time_left
		skip_time_left = skip_start_left
		timer.stop()

func _process(delta):
	if timer and canvas_modulate:
		var current_left: float = timer.time_left
		if is_skipping:
			var speed: float = skip_start_left / maxf(skip_duration, 0.01)
			skip_time_left = maxf(skip_time_left - speed * delta, 0.0)
			current_left = skip_time_left
			if skip_time_left <= 0.0:
				is_skipping = false
				_on_timer_timeout()
				return

		var time_elapsed: float = timer.wait_time - current_left
		var progress: float = time_elapsed / timer.wait_time
		
		if progress < 0.25:
			var weight: float = progress / 0.25
			canvas_modulate.color = sunrise_color.lerp(day_color, weight)
		elif progress < 0.50:
			canvas_modulate.color = day_color
		elif progress < 0.75:
			var weight: float = (progress - 0.50) / 0.25
			if weight < 0.5:
				canvas_modulate.color = day_color.lerp(sunset_color, weight * 2.0)
			else:
				canvas_modulate.color = sunset_color.lerp(night_color, (weight - 0.5) * 2.0)
		else:
			var weight: float = (progress - 0.75) / 0.25
			if weight < 0.8:
				canvas_modulate.color = night_color
			else:
				var dawn_weight: float = (weight - 0.8) / 0.2
				canvas_modulate.color = night_color.lerp(sunrise_color, dawn_weight)
				
	if energy_bar:
		energy_bar.value = global.energy

func _on_timer_timeout():
	global.energy = 100
	global.current_day += 1
	
	if global.current_day >= 15:
		get_tree().change_scene_to_file("res://nodes/end.tscn")
	else:
		get_tree().change_scene_to_file("res://nodes/wheel.tscn")
