@icon("res://Assets/Icons/Destroy Tile Icon.png")
## Ability 7
class_name DestroyTile
extends Area2D

## An [AnimatedSprite2D] that hold the animations for [b]Dash Tiles[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
## The [CollisionShape2D] for [b]Dash Tiles[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

signal get_destroy(ability_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and Ability.ability_count < 5 and !collision_shape.disabled:
		
		get_destroy.emit(7, animated_sprite, collision_shape)
		collision_shape.disabled = true
		
		animated_sprite.play("tile_disable")
		await animated_sprite.animation_finished
