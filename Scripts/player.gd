extends CharacterBody2D

# Child Nodes
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dr_up: RayCast2D = $DashRay/UpDash
@onready var dr_down: RayCast2D = $DashRay/DownDash
@onready var dr_left: RayCast2D = $DashRay/LeftDash
@onready var dr_right: RayCast2D = $DashRay/RightDash


# Sprite Frames for Dashes
const OMNI = preload("res://Assets/Animations/Player/Player Omni Dash.tres")
const NODE_U = preload("res://Assets/Animations/Player/Player Node Dash-U.tres")
const NODE_D = preload("res://Assets/Animations/Player/Player Node Dash-D.tres")
const NODE_L = preload("res://Assets/Animations/Player/Player Node Dash-L.tres")
const NODE_R = preload("res://Assets/Animations/Player/Player Node Dash-R.tres")
const AXIS_H = preload("res://Assets/Animations/Player/Player Axis Dash-H.tres")
const AXIS_V = preload("res://Assets/Animations/Player/Player Axis Dash-V.tres")

var dash_frames = [OMNI, NODE_U, NODE_D, NODE_L, NODE_R, AXIS_H, AXIS_V]


var TILE_SIZE: Vector2 = Vector2(16, 16)
var sprite_node_pos_tween: Tween
var tile_move = 1
var can_move = false



func _process(_delta: float) -> void:
	if !sprite_node_pos_tween or !sprite_node_pos_tween.is_running():
		if Input.is_action_pressed("up") and can_move:
			if $DashRay/UpDash.enabled and !$DashRay/UpDash.is_colliding():
				_move(Vector2(0, -1 * tile_move))
				_reset_player()
			elif !$BaseRay/Up.is_colliding():
				_move(Vector2(0, -1))
		
		
		elif Input.is_action_pressed("down") and can_move:
			if $DashRay/DownDash.enabled and !$DashRay/DownDash.is_colliding():
				_move(Vector2(0, tile_move))
				_reset_player()
			elif !$BaseRay/Down.is_colliding():
				_move(Vector2(0, 1))
		
		
		elif Input.is_action_pressed("left") and can_move:
			if $DashRay/LeftDash.enabled and !$DashRay/LeftDash.is_colliding():
				_move(Vector2(-1 * tile_move, 0))
				_reset_player()
			elif !$BaseRay/Left.is_colliding():
				_move(Vector2(-1, 0))
		
		
		elif Input.is_action_pressed("right") and can_move:
			if $DashRay/RightDash.enabled and !$DashRay/RightDash.is_colliding():
				_move(Vector2(tile_move, 0))
				_reset_player()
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


func _set_indicate_anim(run: bool):
	if GameData.abilities[0] in range(0,7) and run:
		animated_sprite.sprite_frames = dash_frames[GameData.abilities[0]]
		animated_sprite.play("indicate_ability")


func _on_get_ability() -> void:
	if GameData.abilities[0] in range(0,7):
		animated_sprite.sprite_frames = dash_frames[GameData.abilities[0]]
		animated_sprite.play("power_up")
	# Fill in animation-related code once new anims are finished


func _on_activate_ability() -> void:
	if GameData.abilities[0] in range(0,7):
		_on_dash(GameData.abilities[0])
	
	# Leaving room for any future abilities
	
	


func _on_dash(dash_index: int) -> void:
	tile_move = 2
	
	if dash_index == 0: # Omni Dash
		print ("Omni")
		dr_up.enabled = true
		dr_down.enabled = true
		dr_left.enabled = true
		dr_right.enabled = true
	
	elif dash_index == 1: # Node UP
		dr_up.enabled = true
	elif dash_index == 2: # Node DOWN
		dr_down.enabled = true
	elif dash_index == 3: # Node LEFT
		dr_left.enabled = true
	elif dash_index == 4: # Node RIGHT
		dr_right.enabled = true
	
	elif dash_index == 5: # Axis HORZ
		dr_left.enabled = true
		dr_right.enabled = true
	elif dash_index == 6: # Axis VERT
		dr_up.enabled = true
		dr_down.enabled = true
	
	GameData.use_interact_key = false
	animated_sprite.play("activate_start")
	await animated_sprite.animation_finished
	animated_sprite.play("activate_loop")


func _reset_player():
	GameData.temp_col_store.disabled = false
	GameData.temp_col_store = null
	
	GameData.use_interact_key = true
	GameData.use_ability_key = true
	tile_move = 1
	
	dr_up.enabled = false
	dr_down.enabled = false
	dr_left.enabled = false
	dr_right.enabled = false
	
	animated_sprite.play("power_down")
	await animated_sprite.animation_finished
	if GameData.ability_count > 0:
		_set_indicate_anim(true)
	else:
		animated_sprite.play("default")
