extends ColorRect

@export var new_color: Color

func _ready() -> void:
	EventBus.on_goal_activated.connect(change_color)


func change_color() -> void:
	create_tween().tween_property(self, "color", new_color, 0.5)
