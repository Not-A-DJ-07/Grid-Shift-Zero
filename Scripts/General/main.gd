## [b]Essentially the Game Manager for the project.[/b][br][br]
## Primary Functions:[br]
## | - Level Loading and Transitions[br]
## | - HUD Management[br]
## | - Signal Handling
extends Node2D

## The HUD [CanvasLayer].
@onready var hud: CanvasLayer = $HUD
## The [ColorRect] used for the fade transition.
@onready var fade: ColorRect = $HUD/Fade
## The [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img].
@onready var ability_hud: Node2D = $"HUD/Ability HUD"
@onready var trigger_hud_label: RichTextLabel = $HUD/TriggerHUDLabel
@onready var module_hud_label: RichTextLabel = $Menus/PauseMenu/ModuleHUDLabel
@onready var result_screen: Control = $Menus/ResultScreen


## Represents the current level number.
var level: int = 0
## The maximum number of levels in the project.
#const MAX_LEVEL: int = 1

var current_level_uid: String = FilePaths.LEVEL_PATHS.level_select

## Holds the LevelRoot Node for the current scene.
var current_level_root: Node = null
## Holds the current level's 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] node.
var player: Node2D = null
## Holds the current level's 
## [b]Goal Tile[/b] [img width=32]res://Assets/Icons/Goal Tile Icon.png[/img].
var goal_tiles: Node2D = null

# Trigger Control Variables
## Stores the total number of  
## [b]Trigger Tiles [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img] 
## in the current level.
var trig_total: int = 0
## Increments the amount of 
## [b]Trigger Tiles [/b] [img width=32]res://Assets/Icons/Trigger Tile Icon.png[/img] 
## collected by the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img].
var trig_num: int = 0

# Module Variables
var module_total = 0
var module_count = 0


func _ready() -> void:
	# Enable HUD + transitions
	hud.visible = true
	EventBus.on_module_collected.connect(on_module_collected)
	#SaveLoad.save_game()
	SettingsSignalBus.emit_set_settings_dictionary(SettingsContainer.create_storage_dictionary())

# ----------------------
# LEVEL MANAGEMENT
# ----------------------

## [b]Loads the level.[/b][br][br]
## | - Plays level transition[br]| - Updates [member current_level_root][br]
## | - Runs [method _setup_level][br]| - Resets 
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img] 
## with [method AbilityController._reset]
func _load_level(level_uid: String, first_load: bool) -> void:
	GameData.current_level = level_uid
	GameData.can_pause = false
	# Fade out
	if !first_load:
		await _fade(1.0)
		
	if level_uid != FilePaths.LEVEL_PATHS.level_select: 
		SaveLoad.save_data.current_level = level_uid
	
	if current_level_root:
		current_level_root.queue_free()
	
	current_level_uid = level_uid
	
	# Change level
	#if level_number < MAX_LEVEL:
	#var level_path = "res://Scenes/Levels/level%s.tscn" % level_number
	var level_path = level_uid
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	#current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	EventBus.emit_on_level_selected(false) # disable position smoothing
	
	ability_hud._reset()
	player.ability_component._reset_ability()
	ability_hud.visible = true
	trigger_hud_label.visible = true
	module_hud_label.visible = true
	await _fade(0.0)
	
	EventBus.emit_on_level_selected(true) # Re-enable position smoothing
	
	current_level_root.name = "LevelRoot"
	player.movement.can_move = true
	GameData.can_pause = true
	SaveLoad.save_game()

## Finds necessary nodes and connects signals when called.
func _setup_level(level_root: Node) -> void:
	trigger_hud_label.reset_text()
	module_hud_label.reset_text()
	
	# Connect Modules
	var modules = level_root.get_node_or_null("Modules")
	var temp_mod = module_count
	module_total = 0
	module_count = 0 # find a new place to reset this variable
	if modules:
		for module in modules.get_children():
			module_total += 1
			module.module_collected.connect(on_module_collected)
		if temp_mod > 0:
			module_count = temp_mod
	module_hud_label.collected_module()
	
	# Connect Player
	player = level_root.get_node_or_null("Player")
	if player:
		player.do_something_HUD.connect(_use_ability_player)
		player.ability_component.move_HUD.connect(_move_anim_HUD)
	
	# Connect Goal Tile(s)
	goal_tiles = level_root.get_node_or_null("Goal Tiles")
	if goal_tiles:
		for goal in goal_tiles.get_children():
			goal.level_complete.connect(_on_level_complete)
	
	# Connect Dash Tiles
	var dash_tiles = level_root.get_node_or_null("Dash Tiles")
	if dash_tiles:
		for dash_tile in dash_tiles.get_children():
			dash_tile.get_dash.connect(_on_get_ability)
	
	# Connect Destroy Tiles
	var destroy_tiles = level_root.get_node_or_null("Destroy Tiles")
	if destroy_tiles:
		for destroy_tile in destroy_tiles.get_children():
			destroy_tile.get_destroy.connect(_on_get_ability)
	
	
	# Connect Trigger Tiles
	var trigger_tiles = level_root.get_node_or_null("Trigger Tiles")
	trig_total = 0
	trig_num = 0
	if trigger_tiles:
		for trigger_tile in trigger_tiles.get_children():
			trig_total += 1
			trigger_tile.pressed.connect(_on_trigger_pressed)
	if trig_total > 0:
		trigger_hud_label.set_trigger_count()
	
	


# ----------------------
# SIGNAL HANDLING
# ----------------------

## [b]Called when the current level is complete.[/b][br][br] Increases [member level], disables 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] movement, 
## and calls [method _load_level]
func _on_level_complete(_level_uid: String) -> void:
	player.movement.can_move = false
	GameData.can_pause = false
	result_screen.visible = true
	#if level < MAX_LEVEL:
	#await _load_level(level_uid, false)

## A function triggered by [signal DashTile.get_dash] and [signal DestroyTile.get_destroy].
func _on_get_ability(ability_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D) -> void:
	player.ability_component._get_ability(ability_index, tile_id, col_shape)
	ability_hud._HUD_get_ability(ability_index)


func _use_ability_player() -> void:
	ability_hud._HUD_use_ability()

func _move_anim_HUD(abilities: Array):
	ability_hud.move_anim(abilities)


## Called when [signal TriggerTile.pressed] is emitted.[br][br]
## Increased [member trig_num] and calls [method Goal._on_trigger_complete].
func _on_trigger_pressed() -> void:
	trig_num += 1
	await trigger_hud_label.set_trigger_count()
	if trig_num == trig_total:
		if goal_tiles:
			for goal in goal_tiles.get_children():
				goal._on_trigger_complete()
		trigger_hud_label.on_goal_enable()


func on_module_collected() -> void:
	module_count += 1
	print("MODULE COLLECTED")
	module_hud_label.collected_module()



# ----------------------
# TRANSITIONS
# ----------------------

## Activates the fade transition when called.
func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 0.5)
	await tween.finished
