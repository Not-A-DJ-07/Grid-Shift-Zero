## Script designed for controlling 
## [b]Goal Tiles[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
@icon("res://Assets/Icons/Goal Tile Icon.png")
class_name GoalTile
extends Area2D
## An [AnimatedSprite2D] that holds the animations for
## [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var tutorial_label: Label = $TutorialLabel
@onready var level_complete_sfx: SFXControl = $LevelCompleteSFX

## Determines if the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] 
## can interact with  
## [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
var can_interact := false
var player: Player


@export var level_list = FilePaths.LEVEL_PATHS
@export var current_level: String
var level_uid: String

## Emitted when all
## [b]Triggers [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img]
## in the current level are deactivated and 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] 
## interacts with [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
signal level_complete(level_path: String)


func _ready() -> void:
	if level_list.has(current_level):
		level_uid = level_list[current_level]
	else:
		level_uid = FilePaths.LEVEL_PATHS.level_select
	
	# Connect signals
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)

func _input(_event: InputEvent) -> void:
	# Signals level transition
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and can_interact:
		can_interact = false
		
		level_complete_sfx.play()
		player.animation_component.on_goal() # not good practice but oh well :(
		await level_complete_sfx.finished
		
		level_complete.emit(level_uid) # Potentially remove the level_uid pass
		
		if SaveLoad.save_data["in_progress_levels"].has(level_uid):
			SaveLoad.save_data["in_progress_levels"].erase(level_uid)
		
		if !SaveLoad.save_data["completed_levels"].has(level_uid) and level_uid != FilePaths.LEVEL_PATHS.level_select:
			SaveLoad.save_data.completed_levels.append(level_uid)

## Activates the 
## [b]Goal[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img] tile.
func _on_trigger_complete() -> void:
	animated_sprite.play("activate")
	can_interact = true
	EventBus.emit_on_goal_activated()


func on_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body # not good practice but oh well :(
	
	if SettingsContainer.tutorial_set == true and can_interact:
		tutorial_label.visible = true
		tutorial_label.set_tween(0.0, 1.0, 0.25)


func on_body_exited(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true and can_interact:
		await tutorial_label.set_tween(1.0, 0.0, 0.25)
		tutorial_label.visible = false
