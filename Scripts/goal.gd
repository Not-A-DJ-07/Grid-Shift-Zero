extends Area2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var can_interact := false
signal level_complete

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and can_interact:
		print ("Finish")
		can_interact = false
		level_complete.emit()


func _on_trigger_complete() -> void:
	animated_sprite.play("activated")
	can_interact = true
