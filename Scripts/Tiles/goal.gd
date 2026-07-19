## Script designed for controlling 
## [b]Goal Tiles[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
@icon("res://Assets/Icons/Goal Tile Icon.png")
class_name GoalTile
extends Area2D
## An [AnimatedSprite2D] that holds the animations for
## [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

## Determines if the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] 
## can interact with  
## [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
var can_interact := false
## Emitted when all
## [b]Triggers [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img]
## in the current level are deactivated and 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] 
## interacts with [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
signal level_complete


func _process(_delta: float) -> void:
	# Signals level transition
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and can_interact:
		print ("Finish")
		can_interact = false
		level_complete.emit()

## Activates the 
## [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img] tile.
func _on_trigger_complete() -> void:
	animated_sprite.play("activated")
	can_interact = true
