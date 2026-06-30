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


signal get_dash
signal use_dash
var can_interact = true

var uses := 0

func _ready() -> void:
	# Determine dash type and sprite roation
	if omni_dash: # probably redundant
		pass
	elif node_dash:
		animated_sprite.sprite_frames = NODE_ANIM
		match node_direction:
			NodeDirections.UP:
				animated_sprite.rotation_degrees = -90 # Arrow points up
			NodeDirections.DOWN:
				animated_sprite.rotation_degrees = 90 # Arrow points down
			NodeDirections.LEFT:
				animated_sprite.rotation_degrees = 180 # Arrow points left
			NodeDirections.RIGHT:
				pass
	elif axis_dash:
		animated_sprite.sprite_frames = AXIS_ANIM
		match axis_direction:
			AxisDirections.HORIZONTAL:
				print ("AD Horizontal")
			AxisDirections.VERTICAL:
				print ("AD Vertical")
				animated_sprite.rotation_degrees = 90


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and can_interact:
		get_dash.emit()
		collision_shape.disabled = true
		print ("Dash Added")
		animated_sprite.play("tile_disable")
		await animated_sprite.animation_finished
		
	
	
	
	if Input.is_action_just_pressed("ability") and collision_shape.disabled:
		print ("Dash Used")
		use_dash.emit()
		if animated_sprite.is_playing():
			await animated_sprite.animation_finished
			animated_sprite.play("tile_enable")
		else:
			animated_sprite.play("tile_enable")
			await animated_sprite.animation_finished
		
		collision_shape.disabled = false


func _on_player_can_dash() -> void:
	can_interact = !can_interact
