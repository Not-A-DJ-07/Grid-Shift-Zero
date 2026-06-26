extends Node2D
@onready var fade: ColorRect = $HUD/Fade

var level: int = 0
var current_level_root: Node = null


func _ready() -> void:
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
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


func _setup_level(level_root: Node) -> void:
	# Connect goal - WIP
	var goal = level_root.get_node_or_null("Goal")
	if goal:
		goal.body_entered.connect(_on_exit_body_entered)

# ----------------------
# SIGNAL HANDLING
# ----------------------

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level += 1
		_load_level(level, false)

# ----------------------
# TRANSITIONS
# ----------------------

func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 1.0)
	await tween.finished
