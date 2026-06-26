extends Node2D
@onready var fade: ColorRect = $HUD/Fade

var level: int = 0
var current_level_root: Node = null
var player : Node2D = null

func _ready() -> void:
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
	
	player = current_level_root.get_node_or_null("Player")
	player.can_move = false
	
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
	var level_path = "res://Scenes/Levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	
	
	await _fade(0.0)
	player.can_move = true


func _setup_level(level_root: Node) -> void:
	# Connect Player
	player = level_root.get_node_or_null("Player")
	
	# Connect Goal
	var goal = level_root.get_node_or_null("Goal")
	if goal:
		goal.level_complete.connect(_on_level_complete)
	
	# Connect Dash Tiles
	var dash_tiles = level_root.get_node_or_null("Dash Tiles")
	if dash_tiles:
		for dash_tile in dash_tiles.get_children():
			dash_tile.get_dash.connect(_on_get_dash)
			dash_tile.use_dash.connect(_on_use_dash)
		
	


# ----------------------
# SIGNAL HANDLING
# ----------------------

func _on_level_complete() -> void:
	level += 1
	player.can_move = false
	await _load_level(level, false)

func _on_get_dash() -> void:
	player.animated_sprite.play("power_up")
	
func _on_use_dash() -> void:
	player._on_powerup_use_dash()


# ----------------------
# TRANSITIONS
# ----------------------

func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 0.25)
	await tween.finished
