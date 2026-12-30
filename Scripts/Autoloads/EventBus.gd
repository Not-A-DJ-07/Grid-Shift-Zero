extends Node

# Signals --------------------------------------
signal on_game_saved

signal on_level_selected(state: bool)

signal on_goal_activated()

signal on_module_collected()

signal on_camera_zone_entered(checkpoint: Vector2)


# Functions ------------------------------------
func emit_on_game_saved() -> void:
	on_game_saved.emit()

func emit_on_level_selected(state: bool) -> void:
	on_level_selected.emit(state)

func emit_on_goal_activated() -> void:
	on_goal_activated.emit()


func emit_on_module_collected() -> void:
	on_module_collected.emit()

func emit_on_camera_zone_entered(checkpoint: Vector2) -> void:
	on_camera_zone_entered.emit(checkpoint)
