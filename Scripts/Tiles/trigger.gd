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
@onready var tutorial_label: Label = $TutorialLabel
@onready var audio_stream_player: AudioStreamPlayer = $DeactivateSFX

@export var tiles: Array[Node2D]

## Emitted when the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] 
## interacts with a 
## [b]Trigger [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img].
signal pressed

func _ready() -> void:
	# Connect signals
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	for tile in tiles:
		if tile is DashTile or tile is DestroyTile or tile is TeleporterTile or tile is TriggerTile:
			tile.collision_shape.disabled = true
			tile.animated_sprite.play("tile_off")
		if tile is CameraZone:
			tile.monitoring = false

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies():
		audio_stream_player.play()
		pressed.emit()
		animated_sprite.play("deactivate")
		# Disables interactability
		collision_shape.disabled = true
		
		for tile in tiles:
			if tile is DashTile or tile is DestroyTile:
				tile.animated_sprite.play("tile_enable")
				tile.collision_shape.disabled = false
			
			if tile is TeleporterTile:
				tile.on_trigger_activate()
			
			if tile is TriggerTile:
				tile.animated_sprite.play_backwards("deactivate")
				tile.collision_shape.disabled = false
			
			if tile is CameraZone:
				tile.monitoring = true

func on_body_entered(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		tutorial_label.visible = true
		tutorial_label.set_tween(0.0, 1.0, 0.25)


func on_body_exited(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		await tutorial_label.set_tween(1.0, 0.0, 0.25)
		tutorial_label.visible = false
