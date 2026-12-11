extends Node2D

@onready var player: Player = $Player


func _ready() -> void:
	
	var saved_pos = SaveLoad.save_data["level_data"]["level_1"]["level_1_saved_pos"]
	if not saved_pos.begins_with("Vector2"):
		saved_pos = "Vector2" + saved_pos
		player.position = str_to_var(saved_pos)
	else:
		player.position = saved_pos
