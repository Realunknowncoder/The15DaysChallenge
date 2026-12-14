extends Label





func _process(delta):
	$".".text = 'TOOL = "' + str(global.tool) + '"'
	$"../day".text = 'DAY = "' + str(global.current_day) + '"'
