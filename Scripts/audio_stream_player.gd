extends AudioStreamPlayer



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var goal = get_parent().get_node_or_null("Goal")
	goal.level_complete.connect(on_level_change)
	
	
	var pause_menu = get_parent().get_parent().get_node_or_null("Menus").get_node_or_null("PauseMenu")
	pause_menu.scene_change.connect(on_level_change)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause"):
		if get_tree().paused:
			#volume_db = -12.0
			create_tween().tween_property(self, "volume_db", -12.0, 0.1)
		else:
			#volume_db = -18.0
			create_tween().tween_property(self, "volume_db", -18.0, 0.1)

func on_level_change():
	create_tween().tween_property(self, "volume_db", -80, 0.5)
	#print(pause_menu)
