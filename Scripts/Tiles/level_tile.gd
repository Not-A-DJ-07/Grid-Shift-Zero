@icon("res://Assets/Icons/Level Tile Icon.png")
class_name LevelTile
extends Area2D

@onready var interact_sfx: SFXControl = $InteractSFX
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_trigger_zone: Area2D = $AnimationTriggerZone
@onready var level_label: Label = $LevelLabel
@onready var tutorial_label: Label = $TutorialLabel
@onready var player: Player = $"../../Player"


@export var level_list = FilePaths.LEVEL_PATHS
@export var level_key: String
@export var label_suffix: String
@export_category("Other")
@export var tiles: Array[Node2D]
@export var is_level_finished: bool = false

var level_uid: String
var main: Node2D



#var mat = material as ShaderMaterial
var completed_palette = preload("res://Assets/Palettes/Level Tile/Completed Level Tile.png")
var in_progress_palette = preload("res://Assets/Palettes/Level Tile/In-Progress Level Tile.png")

func _ready() -> void:
	main = get_node("/root/Main/")
	if str(SaveLoad.save_data["level_data"]["level_select"]["level_select_saved_pos"]) == str(position):
		player.position = position
	
	if level_list.has(level_key):
		level_uid = level_list[level_key]
	else:
		level_uid = FilePaths.LEVEL_PATHS.level_select
	
	var mat = material as ShaderMaterial
	if SaveLoad.save_data["completed_levels"].has(level_uid):
		is_level_finished = true
		if mat:
			mat.set_shader_parameter("new_palette", completed_palette)
		level_label.add_theme_color_override("font_color", Color("eeeeee"))
		level_label.add_theme_color_override("font_outline_color", Color("137318"))
		level_label.add_theme_color_override("font_shadow_color", Color("137318"))
	elif SaveLoad.save_data["in_progress_levels"].has(level_uid):
		if mat:
			mat.set_shader_parameter("new_palette", in_progress_palette)
		level_label.add_theme_color_override("font_color", Color("eeeeee"))
		level_label.add_theme_color_override("font_outline_color", Color("bb0000"))
		level_label.add_theme_color_override("font_shadow_color", Color("bb0000"))
	
	if !is_level_finished:
		for tile in tiles:
			if tile is DashTile or tile is DestroyTile or tile is TeleporterTile or tile is TriggerTile:
				tile.collision_shape.disabled = true
				tile.animated_sprite.play("tile_off")
				tile.visible = false
			if tile is CameraZone:
				tile.monitoring = false
	
	# Connect singals
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	
	# Connect child signals
	animation_trigger_zone.body_entered.connect(on_atz_body_entered)
	animation_trigger_zone.body_exited.connect(on_atz_body_exited)

func _input(_event: InputEvent) -> void:
	# Signals level transition
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies():
		if !SaveLoad.save_data["in_progress_levels"].has(level_uid):
			SaveLoad.save_data["in_progress_levels"].append(level_uid)
			
		SaveLoad.save_data.level_data.level_select["level_select_saved_pos"] = position
		SaveLoad.save_game()
		
		for i in 4:
			interact_sfx.play()
			interact_sfx.random_pitch()
		await main._load_level(level_uid, false)
		


func on_body_entered(body: Node2D) -> void:
	if body is Player:
		if SettingsContainer.tutorial_set == true:
			tutorial_label.visible = true
			tutorial_label.set_tween(0.0, 1.0, 0.25)
		level_label.visible = true
		level_label.set_tween(0.0, 1.0, 0.25)

func on_body_exited(body: Node2D) -> void:
	if body is Player:
		if SettingsContainer.tutorial_set == true:
			tutorial_label.set_tween(1.0, 0.0, 0.25)
		await level_label.set_tween(1.0, 0.0, 0.25)
		tutorial_label.visible = false
		level_label.visible = false


func on_atz_body_entered(body: Node2D) -> void:
	if body is Player:
		animated_sprite.play("activate")
		await animated_sprite.animation_finished
		animated_sprite.play("tile_on")

func on_atz_body_exited(body: Node2D) -> void:
	if body is Player:
		animated_sprite.play_backwards("activate")
		await animated_sprite.animation_finished
		animated_sprite.play("tile_off")
