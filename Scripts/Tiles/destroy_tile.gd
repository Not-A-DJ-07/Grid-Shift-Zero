@icon("res://Assets/Icons/Destroy Tile Icon.png")
## Ability 7
class_name DestroyTile
extends Area2D

## An [AnimatedSprite2D] that hold the animations for [b]Dash Tiles[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
## The [CollisionShape2D] for [b]Dash Tiles[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var tutorial_label: Label = $TutorialLabel
@onready var power_down_sfx: SFXControl = $PowerDownSFX

signal get_destroy(ability_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D)


func _ready() -> void:
	# Connect signals
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and Ability.ability_count < 5 and !collision_shape.disabled:
		power_down_sfx.random_pitch()
		power_down_sfx.play()
		
		get_destroy.emit(7, animated_sprite, collision_shape)
		collision_shape.disabled = true
		
		animated_sprite.play("tile_disable")
		await animated_sprite.animation_finished


#region - Tutorial Label
func on_body_entered(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		tutorial_label.visible = true
		tutorial_label.set_tween(0.0, 1.0, 0.25)


func on_body_exited(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		await tutorial_label.set_tween(1.0, 0.0, 0.25)
		tutorial_label.visible = false
#endregion
