extends Node2D

@onready var movement_tutorial: RichTextLabel = $MovementTutorial
@onready var interact_tutorial: RichTextLabel = $InteractTutorial
@onready var level_1: LevelTile = $"Level Tiles/Level1"


func _ready() -> void:
	if level_1.is_level_finished:
		movement_tutorial.visible = false
		interact_tutorial.visible = false
