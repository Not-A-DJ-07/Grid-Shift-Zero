class_name MovementComponent
extends Node

#region
@export_category("Nodes")
@export var player: CharacterBody2D
@export var anim_sprite: AnimatedSprite2D

@export_group("Base Rays")
# Base Raycasts
@export var base_up: RayCast2D
@export var base_down: RayCast2D
@export var base_left: RayCast2D
@export var base_right: RayCast2D

@export_group("Dash Rays")
# Dash Raycasts
@export var dash_up: RayCast2D
@export var dash_down: RayCast2D
@export var dash_left: RayCast2D
@export var dash_right: RayCast2D
#endregion

# Sound Effects
@onready var move_sfx: AudioStreamPlayer = $MoveSFX
@onready var dash_sfx: SFXControl = $DashSFX

## The size of a movement tile for the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img].
var TILE_SIZE: Vector2 = Vector2(32, 32)
## [Tween] for tile movement.
var sprite_node_pos_tween: Tween
## Used to enable/disable 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] movement.
var can_move = true
## Determines the number of tiles the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] will move.[br][br]
## Increased to [code]2[/code] for a 
## [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
var tile_move: int = 1
var dash_distance: int = 2

var input_stack: Array[String] = []

signal force_destroy_update

func _process(_delta: float) -> void:
	if !sprite_node_pos_tween or !sprite_node_pos_tween.is_running():
		var direction = get_input_direction()
		if direction and can_move:
			_try_move(direction)
			if Ability.destroy_active:
				force_destroy_update.emit()

# Recommended by Claude ***USE WITH CAUTION***
func _unhandled_input(event):
	for action in ["move_up", "move_down", "move_left", "move_right"]:
		if event.is_action_pressed(action):
			input_stack.erase(action)   # avoid duplicates
			input_stack.append(action)  # most recent goes to the end
		elif event.is_action_released(action):
			input_stack.erase(action)

func get_input_direction():
	# Walk from most-recently-pressed to least
	for i in range(input_stack.size() - 1, -1, -1):
		match input_stack[i]:
			"move_up":
				return Vector2.UP
			"move_down":
				return Vector2.DOWN
			"move_left":
				return Vector2.LEFT
			"move_right":
				return Vector2.RIGHT
	return Vector2.ZERO

# Old function (keeping in case of issues with AI-assisted code)
#func get_input_direction():
#	if Input.is_action_pressed("move_up"):
#		return Vector2.UP
#	if Input.is_action_pressed("move_down"):
#		return Vector2.DOWN
#	if Input.is_action_pressed("move_left"):
#		return Vector2.LEFT
#	if Input.is_action_pressed("move_right"):
#		return Vector2.RIGHT
#	return Vector2.ZERO

func _try_move(direction: Variant):
	var base_ray: RayCast2D
	var dash_ray: RayCast2D
	tile_move = 0
	
	match direction:
		Vector2.UP:
			base_ray = base_up
			dash_ray = dash_up
		Vector2.DOWN:
			base_ray = base_down
			dash_ray = dash_down
		Vector2.LEFT:
			base_ray = base_left
			dash_ray = dash_left
		Vector2.RIGHT:
			base_ray = base_right
			dash_ray = dash_right
	
	if dash_ray.enabled:
		dash_ray.force_raycast_update()
	if dash_ray.enabled and !dash_ray.is_colliding():
		tile_move = dash_distance
		#player.ability_component._reset_ability()
	elif !base_ray.is_colliding():
		tile_move = 1
	
	## SFX
	if tile_move == dash_distance:
		dash_sfx.random_pitch()
		dash_sfx.play()
	if tile_move == 1:
		move_sfx.random_pitch()
		move_sfx.play()
	
	_move(direction * tile_move)
	
	
	if tile_move > 1:
		player.ability_component._reset_player(false)
		tile_move = 1

## Updates the [b]Player's[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img]
func _move(dir: Vector2):
	player.global_position += dir * TILE_SIZE
	anim_sprite.global_position -= dir * TILE_SIZE
	
	if sprite_node_pos_tween:
		sprite_node_pos_tween.kill()
	sprite_node_pos_tween = create_tween()
	sprite_node_pos_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	sprite_node_pos_tween.tween_property(
		anim_sprite, #player
		"global_position",
		player.global_position, 0.185
	).set_trans(Tween.TRANS_SINE)
	#await sprite_node_pos_tween.finished
	#player.can_move = true
	
