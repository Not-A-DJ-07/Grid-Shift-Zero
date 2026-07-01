extends CharacterBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dr_up: RayCast2D = $DashRay/UpDash
@onready var dr_down: RayCast2D = $DashRay/DownDash
@onready var dr_left: RayCast2D = $DashRay/LeftDash
@onready var dr_right: RayCast2D = $DashRay/RightDash


# Sprite Frames for Dashes
const OMNI = preload("res://Assets/Animations/Player/Player Omni Dash.tres")
const NODE = preload("res://Assets/Animations/Player/Player Node Dash.tres")
const AXIS = preload("res://Assets/Animations/Player/Player Axis Dash.tres")

var dash_frames = [OMNI, NODE, AXIS]

var TILE_SIZE: Vector2 = Vector2(16, 16)
var sprite_node_pos_tween: Tween
var tile_move = 1
var can_move = false

signal can_dash



func _process(_delta: float) -> void:
	if !sprite_node_pos_tween or !sprite_node_pos_tween.is_running():
		if Input.is_action_pressed("up") and can_move:
			if $DashRay/UpDash.enabled and !$DashRay/UpDash.is_colliding():
				_move(Vector2(0, -1 * tile_move))
				_reset_movement()
			elif !$BaseRay/Up.is_colliding():
				_move(Vector2(0, -1))
		
		
		elif Input.is_action_pressed("down") and can_move:
			if $DashRay/DownDash.enabled and !$DashRay/DownDash.is_colliding():
				_move(Vector2(0, tile_move))
				_reset_movement()
			elif !$BaseRay/Down.is_colliding():
				_move(Vector2(0, 1))
		
		
		elif Input.is_action_pressed("left") and can_move:
			if $DashRay/LeftDash.enabled and !$DashRay/LeftDash.is_colliding():
				_move(Vector2(-1 * tile_move, 0))
				_reset_movement()
			elif !$BaseRay/Left.is_colliding():
				_move(Vector2(-1, 0))
		
		
		elif Input.is_action_pressed("right") and can_move:
			if $DashRay/RightDash.enabled and !$DashRay/RightDash.is_colliding():
				_move(Vector2(tile_move, 0))
				_reset_movement()
			elif !$BaseRay/Right.is_colliding():
				_move(Vector2(1, 0))
		


func _move(dir: Vector2):
	global_position += dir * TILE_SIZE
	$AnimatedSprite2D.global_position -= dir * TILE_SIZE
	
	if sprite_node_pos_tween:
		sprite_node_pos_tween.kill()
	sprite_node_pos_tween = create_tween()
	sprite_node_pos_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	sprite_node_pos_tween.tween_property($AnimatedSprite2D, "global_position", global_position, 0.185).set_trans(Tween.TRANS_SINE)


func _on_powerup_get_dash(dash_type: int, rotate_sprite: int) -> void:
	animated_sprite.rotation_degrees = rotate_sprite
	animated_sprite.sprite_frames = dash_frames[dash_type]
	animated_sprite.play("power_up")
	await animated_sprite.animation_finished


func _on_powerup_activate_dash(dash_type: int) -> void:
	tile_move = 2
	can_dash.emit()
	
	if dash_type == 0: # Omni Dash
		dr_up.enabled = true
		dr_down.enabled = true
		dr_left.enabled = true
		dr_right.enabled = true
	elif dash_type == 1: # Node Dash
		if animated_sprite.rotation_degrees == -90: # UP
			dr_up.enabled = true
		elif animated_sprite.rotation_degrees == 90: # DOWN
			dr_down.enabled = true
		elif animated_sprite.rotation_degrees == 180: # LEFT
			dr_left.enabled = true
		else: # RIGHT
			dr_right.enabled = true
	
	
	elif dash_type == 2: # Axis Dash
		if animated_sprite.rotation_degrees == 90: # VERT
			dr_up.enabled = true
			dr_down.enabled = true
		else: # HORZ
			dr_left.enabled = true
			dr_right.enabled = true
	
	
	animated_sprite.play("activate_start")
	await animated_sprite.animation_finished
	animated_sprite.play("activate_loop")
	
	

func _reset_movement():
	can_dash.emit()
	tile_move = 1
	
	dr_up.enabled = false
	dr_down.enabled = false
	dr_left.enabled = false
	dr_right.enabled = false
	
	animated_sprite.play("power_down")
	await animated_sprite.animation_finished
	animated_sprite.rotation_degrees = 0
	animated_sprite.play("default")
