extends AudioStreamPlayer


var pause


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var goal = get_parent().get_node_or_null("Goal")
	if goal:
		goal.level_complete.connect(on_level_change)
	
	
	var pause_menu = get_parent().get_parent().get_node_or_null("Menus").get_node_or_null("PauseMenu")
	
	if pause_menu:
		pause_menu.scene_change.connect(on_volume_change)
		pause_menu.resume.connect(on_volume_change)
		pause = pause_menu
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause"):
		if get_tree().paused and pause.visible:
			#volume_db = -12.0
			on_volume_change(-12.0)
		else:
			#volume_db = -18.0
			on_volume_change(-18.0)

func on_level_change():
	create_tween().tween_property(self, "volume_db", -80, 0.5)
	#stop()

func on_volume_change(volume: float) -> void:
	create_tween().tween_property(self, "volume_db", volume, 0.1)
