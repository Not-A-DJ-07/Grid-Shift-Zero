extends Area2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


signal get_dash
signal use_dash
var can_interact = true

var uses := 0

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and can_interact:
		get_dash.emit()
		collision_shape.disabled = true
		print ("Dash Added")
		animated_sprite.play("deactivate")
		await animated_sprite.animation_finished
		
	
	
	
	if Input.is_action_just_pressed("ability") and collision_shape.disabled:
		print ("Dash Used")
		use_dash.emit()
		if animated_sprite.is_playing():
			await animated_sprite.animation_finished
			animated_sprite.play("activate")
		else:
			animated_sprite.play("activate")
			await animated_sprite.animation_finished
		
		collision_shape.disabled = false


func _on_player_can_dash() -> void:
	can_interact = !can_interact
