extends Node

# Signals --------------------------------------
signal on_game_saved

signal on_level_selected(state: bool)

signal on_goal_activated()

signal on_module_collected()


# Functions ------------------------------------
func emit_on_game_saved() -> void:
	on_game_saved.emit()

func emit_on_level_selected(state: bool):
	on_level_selected.emit(state)

func emit_on_goal_activated():
	on_goal_activated.emit()


func emit_on_module_collected():
	on_module_collected.emit()
