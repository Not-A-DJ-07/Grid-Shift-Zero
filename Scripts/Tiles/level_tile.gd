@icon("res://Assets/Icons/Level Tile Icon.png")
class_name LevelTile
extends Area2D


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_trigger_zone: Area2D = $AnimationTriggerZone
@onready var level_label: Label = $LevelLabel


@export var level_list = FilePaths.LEVEL_PATHS
@export var level_key: String
@export var label_suffix: String

var level_uid: String
var main: Node2D

func _ready() -> void:
	main = get_node("/root/Main/")
	
	if level_list.has(level_key):
		level_uid = level_list[level_key]
	else:
		level_uid = FilePaths.LEVEL_PATHS.level_select
	
	# Connect singals
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	
	# Connect child signals
	animation_trigger_zone.body_entered.connect(on_atz_body_entered)
	animation_trigger_zone.body_exited.connect(on_atz_body_exited)

func _input(_event: InputEvent) -> void:
	# Signals level transition
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies():
		await main._load_level(level_uid, false)


func on_body_entered(_body: Node2D) -> void:
	level_label.visible = true
	level_label.set_tween(0.0, 1.0, 0.25)

func on_body_exited(_body: Node2D) -> void:
	await level_label.set_tween(1.0, 0.0, 0.25)
	level_label.visible = false


func on_atz_body_entered(_body: Node2D) -> void:
	animated_sprite.play("activate")
	await animated_sprite.animation_finished
	animated_sprite.play("tile_on")

func on_atz_body_exited(_body: Node2D) -> void:
	animated_sprite.play_backwards("activate")
	await animated_sprite.animation_finished
	animated_sprite.play("tile_off")
