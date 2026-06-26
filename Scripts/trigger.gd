extends Area2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

##testing stuff
signal pressed

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies():
		print ("Trigger Set")
		pressed.emit()
		animated_sprite.play("deactivate")
		collision_shape.disabled = true
