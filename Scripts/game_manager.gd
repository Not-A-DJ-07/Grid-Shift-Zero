extends Node

var level = 0
var current_level_root: Node = null


func _ready() -> void:
	current_level_root = get_node("LevelRoot")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
