@icon("res://Assets/Icons/Player Icon.png")
class_name Player
extends CharacterBody2D
## Class for the [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img].

#region - Child Nodes

## An [AnimatedSprite2D] that holds the [SpriteFrames] and aniamtions for [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img].
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

## The [u]upward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_up: RayCast2D = $DashRay/UpDash
## The [u]downward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_down: RayCast2D = $DashRay/DownDash
## The [u]leftward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_left: RayCast2D = $DashRay/LeftDash
## The [u]rightward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_right: RayCast2D = $DashRay/RightDash
#endregion

#region - Sprite Frames for Dashes
## [SpriteFrames] for an [color=#ccbc00]Omni Dash[/color].
const OMNI = preload("res://Assets/Animations/Player/Player Omni Dash.tres")
## [SpriteFrames] for a upward [color=f3db00]Node Dash[/color].
const NODE_U = preload("res://Assets/Animations/Player/Player Node Dash-U.tres")
## [SpriteFrames] for a downward [color=f3db00]Node Dash[/color].
const NODE_D = preload("res://Assets/Animations/Player/Player Node Dash-D.tres")
## [SpriteFrames] for a leftward [color=f3db00]Node Dash[/color].
const NODE_L = preload("res://Assets/Animations/Player/Player Node Dash-L.tres")
## [SpriteFrames] for a rightward [color=f3db00]Node Dash[/color].
const NODE_R = preload("res://Assets/Animations/Player/Player Node Dash-R.tres")
## [SpriteFrames] for a horizontal [color=ccaa00]Axis Dash[/color].
const AXIS_H = preload("res://Assets/Animations/Player/Player Axis Dash-H.tres")
## [SpriteFrames] for a vertical [color=ccaa00]Axis Dash[/color].
const AXIS_V = preload("res://Assets/Animations/Player/Player Axis Dash-V.tres")

## An [Array] that holds the ability [SpriteFrames].
var ability_frames: Array[SpriteFrames] = [OMNI, NODE_U, NODE_D, NODE_L, NODE_R, AXIS_H, AXIS_V]
#endregion

#region - Variables
## The size of a movement tile for the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img].
var TILE_SIZE: Vector2 = Vector2(16, 16)
## [Tween] for tile movement.
var sprite_node_pos_tween: Tween
## Determines the number of tiles the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] will move.[br][br]
## Increased to [code]2[/code] for a 
## [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
var tile_move: int = 1
## Used to enable/disable 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] movement.
var can_move: bool = false
#endregion


func _process(_delta: float) -> void:
	if !sprite_node_pos_tween or !sprite_node_pos_tween.is_running():
		if Input.is_action_pressed("up") and can_move:
			if dr_up.enabled:
				dr_up.force_raycast_update()
			if $DashRay/UpDash.enabled and !$DashRay/UpDash.is_colliding():
				_move(Vector2(0, -1 * tile_move))
				_reset_ability()
			elif !$BaseRay/Up.is_colliding():
				_move(Vector2(0, -1))
		
		
		elif Input.is_action_pressed("down") and can_move:
			if dr_down.enabled:
				dr_down.force_raycast_update()
			if $DashRay/DownDash.enabled and !$DashRay/DownDash.is_colliding():
				_move(Vector2(0, tile_move))
				_reset_ability()
			elif !$BaseRay/Down.is_colliding():
				_move(Vector2(0, 1))
		
		
		elif Input.is_action_pressed("left") and can_move:
			if dr_left.enabled:
				dr_left.force_raycast_update()
			if $DashRay/LeftDash.enabled and !$DashRay/LeftDash.is_colliding():
				_move(Vector2(-1 * tile_move, 0))
				_reset_ability()
			elif !$BaseRay/Left.is_colliding():
				_move(Vector2(-1, 0))
		
		
		elif Input.is_action_pressed("right") and can_move:
			if dr_right.enabled:
				dr_right.force_raycast_update()
			if $DashRay/RightDash.enabled and !$DashRay/RightDash.is_colliding():
				dr_right.force_raycast_update()
				_move(Vector2(tile_move, 0))
				_reset_ability()
			elif !$BaseRay/Right.is_colliding():
				_move(Vector2(1, 0))


## Updates the [b]Player's[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img]
## position based on input direction.[br][br]
## Uses a [Tween] to transiton between positions.
func _move(dir: Vector2):
	global_position += dir * TILE_SIZE
	$AnimatedSprite2D.global_position -= dir * TILE_SIZE
	
	if sprite_node_pos_tween:
		sprite_node_pos_tween.kill()
	sprite_node_pos_tween = create_tween()
	sprite_node_pos_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	sprite_node_pos_tween.tween_property($AnimatedSprite2D, "global_position", global_position, 0.185).set_trans(Tween.TRANS_SINE)


## Sets the [SpriteFrames] of [member animated_sprite] relative to [member GameData.abilities][lb] [rb].[br]
## Plays "indicate_ability" animation when called and [code]run == true[/code].
func _set_indicate_anim(run: bool) -> void:
	if run:
		animated_sprite.sprite_frames = ability_frames[GameData.abilities[0]]
		animated_sprite.play("indicate_ability")


## Sets the [SpriteFrames] of [member animated_sprite] relative to [member GameData.abilities][lb] [rb].[br]
## Plays "power_up" animation when called.
func _on_get_ability() -> void:
	animated_sprite.sprite_frames = ability_frames[GameData.abilities[0]]
	animated_sprite.play("power_up")
	#await animated_sprite.animation_finished
	
	# Leaving room for any future abilities


## Calls respective ability functions when called. Currently supports:[br]
## | - [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img]  
## when [member GameData.abilities][lb] [rb] is between 0 and 6. Calls [method Player._on_dash].
func _on_activate_ability() -> void:
	if GameData.abilities[0] in range(0,7):
		_on_dash(GameData.abilities[0])
	
	# Leaving room for any future abilities


## Controls the functionality of using a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].[br][br]
## | - Sets [member tile_move] to [code]2[/code].[br]
## | - Enables appropriate DashRays.[br]
## | - Disables "interact" input.[br]
## | - Plays "activate" animations.
func _on_dash(dash_index: int) -> void:
	# Increase the number of spaces the Player can move
	tile_move = 2
	
	if dash_index == 0: # Omni Dash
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
	
	# Disable interaction input use
	GameData.use_interact_key = false
	
	# Animation control
	animated_sprite.play("activate_start")
	await animated_sprite.animation_finished
	animated_sprite.play("activate_loop")


## Resets ability-related nodes, variables, and animations.
func _reset_ability():
	# Re-enable used ability's time & delete the ID
	GameData.temp_col_store.disabled = false
	GameData.temp_col_store = null
	
	# Re-enable input use
	GameData.use_interact_key = true
	GameData.use_ability_key = true
	
	# Reset tile movement
	tile_move = 1
	
	# Disable DashRays (indiscriminate of used ability)
	dr_up.enabled = false
	dr_down.enabled = false
	dr_left.enabled = false
	dr_right.enabled = false
	
	# Animation control
	animated_sprite.play("power_down")
	await animated_sprite.animation_finished
	if GameData.ability_count > 0:
		_set_indicate_anim(true)
	else:
		animated_sprite.play("default")
