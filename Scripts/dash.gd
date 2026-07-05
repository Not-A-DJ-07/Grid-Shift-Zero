extends Area2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

const NODE_ANIM = preload("res://Assets/Animations/Tiles/Node Dash Tile.tres")
const AXIS_ANIM = preload("res://Assets/Animations/Tiles/Axis Dash Tile.tres")

@export_category("Dash Type")

@export var node_dash: bool = false
@export var axis_dash: bool = false
@export var omni_dash: bool = true


@export_group("Node Dash", "node_")
enum NodeDirections {UP, DOWN, LEFT, RIGHT}
@export var node_direction: NodeDirections = NodeDirections.RIGHT

@export_group("Axis Dash", "axis_")
enum AxisDirections {HORIZONTAL, VERTICAL}
@export var axis_direction: AxisDirections = AxisDirections.HORIZONTAL

# Variables --------------------------
## 0 for Omni Dash, 1-4 (UDLR) for Node Dash, 5-6 (HV) for Axis Dash
var dash_index = 0
## 0 for Omni Dash, 1 for Node Dash, 2 for Axis Dash
var dash_type = 0
var can_interact = true

# Signals ----------------------------
signal get_dash(dash_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D)
signal use_dash(dash_type: int, dash_index: int)



func _ready() -> void:
	# Determine dash type and sprite roation
	if node_dash:
		dash_type = 1
		animated_sprite.sprite_frames = NODE_ANIM
		match node_direction:
			NodeDirections.UP:
				dash_index = 1 
				animated_sprite.rotation_degrees = -90 # Arrow points up
			NodeDirections.DOWN:
				dash_index = 2
				animated_sprite.rotation_degrees = 90 # Arrow points down
			NodeDirections.LEFT:
				dash_index = 3
				animated_sprite.rotation_degrees = 180 # Arrow points left
			NodeDirections.RIGHT:
				dash_index = 4
	elif axis_dash:
		dash_type = 2
		animated_sprite.sprite_frames = AXIS_ANIM
		match axis_direction:
			AxisDirections.HORIZONTAL:
				dash_index = 5
			AxisDirections.VERTICAL:
				dash_index = 6
				animated_sprite.rotation_degrees = 90 # Arrows point vertically
	else:
		omni_dash = true


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and GameData.ability_count < 5:
		#GameData.ability_count += 1
		
		get_dash.emit(dash_index, animated_sprite, collision_shape)
		collision_shape.disabled = true
		
		animated_sprite.play("tile_disable")
		await animated_sprite.animation_finished
		
		
	if Input.is_action_just_pressed("ability") and collision_shape.disabled:
		use_dash.emit(dash_type, dash_index)
		#if animated_sprite.is_playing():
		#	await animated_sprite.animation_finished
		#	animated_sprite.play("tile_enable")
		#else:
		#	animated_sprite.play("tile_enable")
		#	await animated_sprite.animation_finished
		
		#collision_shape.disabled = false


func _on_player_can_dash() -> void:
	can_interact = !can_interact
