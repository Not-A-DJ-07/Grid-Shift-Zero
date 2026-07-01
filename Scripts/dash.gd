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
## 0 for Omni Dash, 1 for Node Dash, 2 for Axis Dash
var dash_type = 0
var rotate_sprite = 0
var can_interact = true

# Signals ----------------------------
signal get_dash(dash_type: int, rotate_sprite: int)
signal use_dash(dash_type: int)



func _ready() -> void:
	# Determine dash type and sprite roation
	if node_dash:
		dash_type = 1 
		animated_sprite.sprite_frames = NODE_ANIM
		match node_direction:
			NodeDirections.UP:
				rotate_sprite = -90 # Arrow points up
				animated_sprite.rotation_degrees = rotate_sprite 
			NodeDirections.DOWN:
				rotate_sprite = 90 # Arrow points down
				animated_sprite.rotation_degrees = rotate_sprite
			NodeDirections.LEFT:
				rotate_sprite = 180 # Arrow points left
				animated_sprite.rotation_degrees = rotate_sprite
			NodeDirections.RIGHT:
				pass
	elif axis_dash:
		dash_type = 2
		animated_sprite.sprite_frames = AXIS_ANIM
		match axis_direction:
			AxisDirections.HORIZONTAL:
				pass
			AxisDirections.VERTICAL:
				rotate_sprite = 90 # Arrows point vertically
				animated_sprite.rotation_degrees = rotate_sprite
	else:
		omni_dash = true


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and can_interact:
		get_dash.emit(dash_type, rotate_sprite)
		collision_shape.disabled = true
		animated_sprite.play("tile_disable")
		await animated_sprite.animation_finished
		
		
	if Input.is_action_just_pressed("ability") and collision_shape.disabled:
		use_dash.emit(dash_type)
		if animated_sprite.is_playing():
			await animated_sprite.animation_finished
			animated_sprite.play("tile_enable")
		else:
			animated_sprite.play("tile_enable")
			await animated_sprite.animation_finished
		
		collision_shape.disabled = false


func _on_player_can_dash() -> void:
	can_interact = !can_interact
