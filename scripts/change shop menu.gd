extends TextureButton

func _pressed():
	$"..".visible = false
	$"../../sell".visible = true
	global.ui_opened = true
