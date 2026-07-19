## Script designed for controlling 
## [b]Trigger Tiles [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img]
@icon("res://Assets/Icons/Trigger Tile Icon.png")
class_name TriggerTile
extends Area2D

## An [AnimatedSprite2D] that stores the animations of 
## [b]Trigger [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img].
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
## The [CollisionShape2D] of 
## [b]Trigger [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img].
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

## Emitted when the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] 
## interacts with a 
## [b]Trigger [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img].
signal pressed

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies():
		#print ("Trigger Set")
		pressed.emit()
		animated_sprite.play("deactivate")
		# Disables interactability
		collision_shape.disabled = true
