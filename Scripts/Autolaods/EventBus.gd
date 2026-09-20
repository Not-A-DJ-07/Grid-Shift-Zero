extends Node


signal on_level_selected(state: bool)


func emit_on_level_selected(state: bool):
	on_level_selected.emit(state)
