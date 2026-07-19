class_name Ability
extends Node

@export_category("Control Nodes")
@export var player: Player
@export var animation_component: PlayerAnimation

@export_group("Destroy Abiility")
@export var base_rays: Node2D
@export var destroy_rays: Node2D




#region - Previosly GameData
## Keeps track of the number of abilities the 
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] currently has (max of [b]5[/b]).
static var ability_count: int = 0
## Used to enable and disable the use of the "interact" input.
static var use_interact_key: bool = true
## Used to enable and disable the use of the "ability" input.
static var use_ability_key: bool = true
## Stores the ability index ([int]) of obtained abilities (Currently [b]0-6[/b]).
static var abilities: Array = [null, null, null, null, null]
## Temporarily stores a [CollisionShape2D] to prevent getting duplicate abilities.
static var temp_col_store: CollisionShape2D = null


## Resets the variables used for managing 
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img] and
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] abilities.
static func _ability_var_reset() -> void:
	ability_count = 0
	use_interact_key = true
	use_ability_key = true
	temp_col_store = null
	for i in 5:
		abilities[i] = null

#endregion

#region - Arrays
## Stores the [AnimatedSprite2D] ID of the interacted ability tiles.
var tile_slots: Array[AnimatedSprite2D] = [null, null, null, null, null]
## Stores the [CollisionShape2D] ID of the interacted ability tiles.
var collisions: Array[CollisionShape2D] = [null, null, null, null, null]
#endregion

signal move_HUD(abilities: Array)

func _get_ability(ability_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D) -> void:
	tile_slots[ability_count] = tile_id
	collisions[ability_count] = col_shape
	temp_col_store = col_shape
	ability_count += 1
	
	if ability_count < 6:
		abilities[ability_count - 1] = ability_index
	
	if ability_count == 1:
		animation_component._set_sprite_frames()
		animation_component._set_indicate_anim()
	


#region

## Calls respective ability functions when called. Currently supports:[br]
## | - [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img]  
## when [member GameData.abilities][lb] [rb] is between 0 and 7. Calls [method Player._on_dash].
func _on_activate_ability() -> void:
	# Pseudo-disable ability key
	use_ability_key = false
	ability_count -= 1
	
	animation_component._set_sprite_frames()
	# Run Ability Functions
	if abilities[0] in range(0,7):
		_on_dash(abilities[0])
	
	if abilities[0] == 7:
		_on_destroy()
	
	# Leaving room for any future abilities
	
	
	# External Factors
	tile_slots[0].play("tile_enable")
	temp_col_store = collisions[0]
	move_HUD.emit(abilities)
	
	
	for i in 5:
		# Shift array values forward (overwrite array[0])
		#print("Abilities[%s]: %s" % [i, abilities[i]])
		if i + 1 < 5:
			tile_slots[i] = tile_slots[i + 1]
			abilities[i] = abilities[i + 1]
			collisions[i] = collisions[i + 1]
		
		# Set the last value in each array to null
		else:
			tile_slots[i] = null
			abilities[i] = null
			collisions[i] = null


## Controls the functionality of using a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].[br][br]
## | - Enables appropriate DashRays.[br]
## | - Disables "interact" input.[br]
## | - Plays "activate" animations.
func _on_dash(dash_index: int) -> void:
	if dash_index == 0: # Omni Dash
		player.dr_up.enabled = true
		player.dr_down.enabled = true
		player.dr_left.enabled = true
		player.dr_right.enabled = true
	
	elif dash_index == 1: # Node UP
		player.dr_up.enabled = true
	elif dash_index == 2: # Node DOWN
		player.dr_down.enabled = true
	elif dash_index == 3: # Node LEFT
		player.dr_left.enabled = true
	elif dash_index == 4: # Node RIGHT
		player.dr_right.enabled = true
	
	elif dash_index == 5: # Axis HORZ
		player.dr_left.enabled = true
		player.dr_right.enabled = true
	elif dash_index == 6: # Axis VERT
		player.dr_up.enabled = true
		player.dr_down.enabled = true
	
	# Disable interaction input use
	use_interact_key = false
	
	await animation_component._power_up()
	await animation_component._dash()
	
	

## Destroy ability
func _on_destroy() -> void:
	# Disable interaction input use
	use_interact_key = false
	await animation_component._power_up()
	await animation_component._destroy()
	
	for destroy_ray: RayCast2D in destroy_rays.get_children():
		if destroy_ray.is_colliding():
			var tile = destroy_ray.get_collider()
			
			var temp1 = tile.get_child(0)
			var temp2 = tile.get_child(1)
			temp1.play("break")
			temp2.disabled = true
			
	
	for base_ray: RayCast2D in base_rays.get_children():
		if base_ray.is_colliding():
			var tile = base_ray.get_collider()
			
			if tile is  BreakableTile:
				#tile.visible = !tile.visible
				var temp1 = tile.get_child(0)
				var temp2 = tile.get_child(1)
				temp1.play("break")
				temp2.disabled = true
				#tile.queue_free()
				
	
	
	
	
	var countdown: Timer = Timer.new()
	countdown.wait_time = 5.0
	countdown.autostart = true
	if countdown.timeout:
		_reset_player()


#endregion

func _use_ability() -> void:
	
	_reset_player()


## Resets ability-related nodes, variables, and animations.
func _reset_player():
	# Re-enable used ability's time & delete the ID
	temp_col_store.disabled = false
	temp_col_store = null
	
	# Re-enable input use
	use_interact_key = true
	use_ability_key = true
	
	if player.movement.tile_move > 1:
		# Reset tile movement
		player.movement.tile_move = 1
		# Disable DashRays (indiscriminate of used ability)
		player.dr_up.enabled = false
		player.dr_down.enabled = false
		player.dr_left.enabled = false
		player.dr_right.enabled = false
	
	await animation_component._reset()

func _reset_ability():
	ability_count = 0
	use_interact_key = true
	use_ability_key = true
	temp_col_store = null
	for i in 5:
		abilities[i] = null
		tile_slots[i] = null
		collisions[i] = null
