extends Node2D
@onready var hud: CanvasLayer = $HUD
@onready var fade: ColorRect = $HUD/Fade
@onready var ability_overlay: Node2D = $"HUD/Ability Overlay"

var level: int = 0
const MAX_LEVEL: int = 2
var current_level_root: Node = null
var player: Node2D = null
var goal: Node2D = null

# Trigger Control Variables
var trig_total: int = 0
var trig_num: int = 0

func _ready() -> void:
	hud.visible = true
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
	
	player = current_level_root.get_node_or_null("Player")
	player.can_move = false
	
	ability_overlay.ability_player.connect(_use_ability_player)
	ability_overlay.ability_indicate.connect(_player_indicate)
	
	await _load_level(level, true)
	

# ----------------------
# LEVEL MANAGEMENT
# ----------------------

func _load_level(level_number: int, first_load: bool) -> void:
	# Fade out
	if !first_load:
		await _fade(1.0)
		
	
	if current_level_root:
		current_level_root.queue_free()
	
	
	# Change level
	if level_number < MAX_LEVEL:
		var level_path = "res://Scenes/Levels/level%s.tscn" % level_number
		current_level_root = load(level_path).instantiate()
		add_child(current_level_root)
		current_level_root.name = "LevelRoot"
		_setup_level(current_level_root)
		
		
		ability_overlay._reset()
		await _fade(0.0)
		player.can_move = true


func _setup_level(level_root: Node) -> void:
	# Connect Player
	player = level_root.get_node_or_null("Player")
	
	# Connect Goal
	goal = level_root.get_node_or_null("Goal")
	if goal:
		goal.level_complete.connect(_on_level_complete)
	
	# Connect Dash Tiles
	var dash_tiles = level_root.get_node_or_null("Dash Tiles")
	if dash_tiles:
		for dash_tile in dash_tiles.get_children():
			dash_tile.get_dash.connect(_on_get_dash)
	
	# Connect Trigger Tiles
	var trigger_tiles = level_root.get_node_or_null("Trigger Tiles")
	if trigger_tiles:
		trig_total = 0
		trig_num = 0
		for trigger_tile in trigger_tiles.get_children():
			trig_total += 1
			trigger_tile.pressed.connect(_on_trigger_pressed)
	
	


# ----------------------
# SIGNAL HANDLING
# ----------------------

func _on_level_complete() -> void:
	level += 1
	player.can_move = false
	if level < MAX_LEVEL:
		await _load_level(level, false)

func _on_get_dash(dash_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D) -> void:
	ability_overlay._get_ability(dash_index, tile_id, col_shape)
	if GameData.ability_count == 1:
		player._set_indicate_anim(true)
	else:
		player._set_indicate_anim(false)
	

func _use_ability_player() -> void:
	player._on_activate_ability()
	player._on_get_ability()

func _on_trigger_pressed() -> void:
	trig_num += 1
	if trig_num == trig_total:
		goal._on_trigger_complete()
		

func _player_indicate(run: bool) -> void:
	player._set_indicate_anim(run)

# ----------------------
# TRANSITIONS
# ----------------------

func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 0.5)
	await tween.finished
