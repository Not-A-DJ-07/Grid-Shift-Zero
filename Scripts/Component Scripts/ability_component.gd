class_name Ability
extends Node

@export_category("Control Nodes")
@export var player: Player
@export var animation_component: PlayerAnimation

@export_group("Destroy Abiility")
@export var base_rays: Node2D
@export var destroy_rays: Node2D

@onready var tutorial_label: Label = $"../AnimatedSprite2D/TutorialLabel"
@onready var destroy_beep_sfx: SFXControl = $DestroyBeepSFX

# Sound Effects
@onready var destroy_sfx: AudioStreamPlayer = $DestroySFX


var camera: Camera2D = null
static var destroy_active: bool = false
static var ability_active: bool = false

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
static var col_shape_storage: Array[CollisionShape2D] = []

#static var temp_col_store: CollisionShape2D = null


#endregion

#region - Arrays
## Stores the [AnimatedSprite2D] ID of the interacted ability tiles.
var tile_slots: Array[AnimatedSprite2D] = [null, null, null, null, null]
## Stores the [CollisionShape2D] ID of the interacted ability tiles.
var collisions: Array[CollisionShape2D] = [null, null, null, null, null]
#endregion

signal move_HUD(abilities: Array)


func _get_ability(ability_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D) -> void:
	if !ability_active:
		pass
	tile_slots[ability_count] = tile_id
	collisions[ability_count] = col_shape
	
	col_shape_storage.append(col_shape)
	#temp_col_store = col_shape
	ability_count += 1
	
	
	if ability_count < 6:
		abilities[ability_count - 1] = ability_index
		
	if ability_count == 1 and !ability_active:
		animation_component._set_sprite_frames()
		animation_component._set_indicate_anim()
		
	if Ability.ability_count > 0 and SettingsContainer.tutorial_set:
		tutorial_label.visible = true
		tutorial_label.set_tween(0.0, 1.0, 0.5)


#region


func shift_abilities() -> void:
	if SettingsContainer.tutorial_set:
		await tutorial_label.set_tween(1.0, 0.0, 0.1)
		tutorial_label.visible = false
	
	tile_slots[0].play("tile_enable")
	#temp_col_store = collisions[0]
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
	



## Calls respective ability functions when called. Currently supports:[br]
## | - [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img]  
## when [member GameData.abilities][lb] [rb] is between 0 and 7. Calls [method Player._on_dash].
func _on_activate_ability() -> void:
	ability_count -= 1
	
	# Pseudo-disable ability key
	use_ability_key = false
	
	
	# Run Ability Functions
	if abilities[0] in range(0,7):
		animation_component._set_sprite_frames()
		_on_dash(abilities[0])
	
	if abilities[0] == 7:
		animation_component._set_sprite_frames()
		_on_destroy()
	
	# Leaving room for any future abilities
	
	shift_abilities()


func _on_discard_ability() -> void:
	ability_count -= 1
	shift_abilities()
	
	await animation_component._discard()
	_reset_player(true)


## Controls the functionality of using a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].[br][br]
## | - Enables appropriate DashRays.[br]
## | - Disables "interact" input.[br]
## | - Plays "activate" animations.
func _on_dash(dash_index: int) -> void:
	ability_active = true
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
	destroy_active = true
	ability_active = true
	
	# Disable interaction input use
	use_interact_key = false
	await animation_component._power_up()
	
	# Set indicators
	var destroy_indicators: Node2D = Node2D.new()
	destroy_indicators.name = "DestroyIndicators"
	var parent = get_parent()
	parent.add_child(destroy_indicators, true)
	
	var indicator_sprite = load("res://Assets/Player/Destroy Indicator.png")
	var indicators: Array[Sprite2D]
	for i in 8:
		indicators.append(Sprite2D.new())
		indicators[i].name = "Indicator %s" % i
		indicators[i].texture = indicator_sprite
		
		indicators[i].z_index = 4
		indicators[i].z_as_relative = false
		indicators[i].visible = false
		
		destroy_indicators.add_child(indicators[i])
	
	# Set Indicator Positon and Visibility
	var count = 0
	var active = 0
	for destroy_ray: RayCast2D in destroy_rays.get_children():
		var target = destroy_ray.to_global(destroy_ray.target_position)
		indicators[count].global_position = target
		if destroy_ray.is_colliding():
			active += 1
			indicators[count].visible = true
		
		count += 1
	
	for base_ray: RayCast2D in base_rays.get_children():
		var target = base_ray.to_global(base_ray.target_position)
		indicators[count].global_position = target
		if base_ray.get_collider() is BreakableTile:
			active += 1
			indicators[count].visible = true
		
		count += 1
	
	
	if active > 0:
		destroy_beep_sfx.play()
	
	
	await animation_component._destroy()
	if active > 5:
		destroy_sfx.pitch_scale = 0.47
		destroy_sfx.play()
	elif active > 0:
		destroy_sfx.pitch_scale = 0.57
		destroy_sfx.play()
	
	count = 0
	
	
	
	for destroy_ray: RayCast2D in destroy_rays.get_children():
		if destroy_ray.is_colliding():
			var tile = destroy_ray.get_collider()
			
			var temp1 = tile.get_child(0)
			var temp2 = tile.get_child(1)
			temp1.play("break")
			temp2.disabled = true
			count += 1.0
			
	
	for base_ray: RayCast2D in base_rays.get_children():
		if base_ray.is_colliding():
			var tile = base_ray.get_collider()
			
			if tile is BreakableTile:
				var temp1 = tile.get_child(0)
				var temp2 = tile.get_child(1)
				temp1.play("break")
				temp2.disabled = true
				count += 1.0
	
	
	
	if camera:
		if count > 5:
			camera.screen_shake(count / 2, 0.5)
		elif count > 0:
			camera.screen_shake(2.5, 0.5)
	count = 0
	
	var countdown: Timer = Timer.new()
	countdown.wait_time = 5.0
	countdown.autostart = true
	if countdown.timeout:
		_reset_player(false)
		destroy_indicators.queue_free()
	destroy_active = false


func _on_movement_component_force_destroy_update() -> void:
	var parent = get_parent()
	var node = parent.get_node_or_null("DestroyIndicators")
	if node:
		var indicators: Array[Sprite2D]
		for sprites in node.get_children():
			indicators.append(sprites)
		
		var count = 0
		for destroy_ray: RayCast2D in destroy_rays.get_children():
			destroy_ray.force_raycast_update()
			if destroy_ray.is_colliding():
				indicators[count].visible = true
			else:
				indicators[count].visible = false
			count += 1
		
		for base_ray: RayCast2D in base_rays.get_children():
			base_ray.force_raycast_update()
			if base_ray.get_collider() is BreakableTile:
				indicators[count].visible = true
			else:
				indicators[count].visible = false
			count += 1
	

#endregion

#func _use_ability() -> void:
#	_reset_player(false)


## Resets ability-related nodes, variables, and animations.
func _reset_player(discarding: bool):
	ability_active = false
	# Re-enable used ability's tile & delete the ID
	col_shape_storage[0].disabled = false
	col_shape_storage.pop_front()
	
	#temp_col_store.disabled = false
	#temp_col_store = null
	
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
	
	if !discarding:
		await animation_component._reset()

## Resets the variables used for managing 
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img] and
## [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img] abilities.
func _reset_ability():
	ability_count = 0
	use_interact_key = true
	use_ability_key = true
	#temp_col_store = null
	col_shape_storage = []
	for i in 5:
		abilities[i] = null
		tile_slots[i] = null
		collisions[i] = null


func _on_player_send_camera(cam: Camera2D) -> void:
	camera = cam
