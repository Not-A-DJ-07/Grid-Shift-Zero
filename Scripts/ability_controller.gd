## Control script for HUD and ability functionality, and animations for:[br]
## - [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img][br]
## - [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img][br]
## - Ability Tiles:[br]
## |  - [b]Dash Tiles[/b]  [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img][br]
@icon("res://Assets/Icons/HUD Ring Icon.png")
class_name AbilityController
extends Node2D

#region - HUD Components (AS2D)
## An [AnimatedSprite2D] that holds the animations for the [u]belt[/u] of the
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img]
@onready var belt: AnimatedSprite2D = $Belt

## An [AnimatedSprite2D] that holds the animations for [u]Slot 5[/u] of the
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img]
@onready var slot_5: AnimatedSprite2D = $"Slots/Slot 5"
## An [AnimatedSprite2D] that holds the animations for [u]Slot 4[/u] of the
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img]
@onready var slot_4: AnimatedSprite2D = $"Slots/Slot 4"
## An [AnimatedSprite2D] that holds the animations for [u]Slot 3[/u] of the
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img]
@onready var slot_3: AnimatedSprite2D = $"Slots/Slot 3"
## An [AnimatedSprite2D] that holds the animations for [u]Slot 2[/u] of the
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img]
@onready var slot_2: AnimatedSprite2D = $"Slots/Slot 2"
## An [AnimatedSprite2D] that holds the animations for [u]Slot 1[/u] of the
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img]
@onready var slot_1: AnimatedSprite2D = $"Slots/Slot 1"

## An [AnimatedSprite2D] that holds the animations for the [u]ring[/u] of the
## [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img]
@onready var ring: AnimatedSprite2D = $Ring
#endregion

#region - Signals
## Emitted when an ability is used.[br][br]
## Emits to main.gd to run [method Player._on_activate_ability] and [method Player._on_get_ability]
signal ability_player()

## Emitted when an ability is obtained and [member GameData.ability_count] is [code]1[/code].[br][br]
## Emits a [bool] that determines if [method Player._on_set_indicate_anim] will 
## set corresponding [SpriteFrames] and play [color=F3DB00]"indicate_ability"[/color].
signal ability_indicate(can_play: bool)
#endregion

#region - Arrays
## Stores the Ability Slots ([AnimatedSprite2D]). Set in [method Node._ready].
var slots: Array[AnimatedSprite2D] = [null, null, null, null, null]
## Stores the [AnimatedSprite2D] ID of the interacted ability tiles.
var tile_slots: Array[AnimatedSprite2D] = [null, null, null, null, null]
## Stores the [CollisionShape2D] ID of the interacted ability tiles.
var collisions: Array[CollisionShape2D] = [null, null, null, null, null]
#endregion

func _ready() -> void:
	slots = [slot_1, slot_2, slot_3, slot_4, slot_5]


## Updates [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img] 
## and [b]Player[/b] [img wdith=32]res://Assets/Icons/Player Icon.png[/img] when a new ability is obtained.[br]
## - Takes in [param ability_index] for [member GameData.abilities][lb] [rb], [param tile_id] for [member tile_slots][lb] [rb],
## and [param col_shape] for [member collisions][lb] [rb].[br]
## - Increases [member GameData.ability_count] by [code]1[/code].[br]
## - Plays [color=F3DB00][u]Get[/u][/color] animation in [member slots][lb] [rb] based on [member GameData.ability_count][br]
## - Emits [code]false[/code] in [signal ability_indicate] to run [method Player._set_indicate_anim] 
## if [code]GameData.ability_count == 1[/code].[br]
##
func _get_ability(ability_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D) -> void:
	tile_slots[GameData.ability_count] = tile_id
	collisions[GameData.ability_count] = col_shape
	GameData.ability_count += 1
	
	if GameData.ability_count == 1:
		var run = false
		ring.play("Turn On")
		ability_indicate.emit(run)
	
	if GameData.ability_count < 6:
		GameData.abilities[GameData.ability_count - 1] = ability_index
		slots[GameData.ability_count - 1].play("Get A%s - %s" % [GameData.ability_count, ability_index])


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ability") and GameData.ability_count > 0 and GameData.use_ability_key:
		# Pseudo-disable ability key
		GameData.use_ability_key = false
		ability_player.emit()
		GameData.ability_count -= 1
		
		#print("Ability Count: %s" % GameData.ability_count)
		
		tile_slots[0].play("tile_enable")
		GameData.temp_col_store = collisions[0]
		belt.play("Belt Move")
		
		for i in 5:
			#print ( "Pre Slot %s: %s" % [i, GameData.abilities[i]])
			# Play "Move" animations
			if GameData.abilities[i] != null:
				slots[i].play("Move A%s - %s" % [i+1, GameData.abilities[i]])
		
		
		for i in 5:
			# Shift array values forward (overwrite array[0])
			if i + 1 < 5:
				tile_slots[i] = tile_slots[i + 1]
				GameData.abilities[i] = GameData.abilities[i + 1]
				collisions[i] = collisions[i + 1]
			# Set the last value in each array to null
			else:
				tile_slots[i] = null
				GameData.abilities[i] = null
				collisions[i] = null
		
		
		# Ring animation control
		ring.play("Use Ability")
		await ring.animation_finished
		if GameData.ability_count == 0:
			ring.play_backwards("Turn On")
		else:
			ring.play("On")
		
		# Play "Set" animations (stills) or set slot animation to "default"
		for i in 5:
			#print ( "Post Slot %s: %s" % [i, GameData.abilities[i]])
			if GameData.abilities[i] != null:
				slots[i].play("Set A%s - %s" % [i+1, GameData.abilities[i]])
			else:
				slots[i].play("default")
		#print("--------------------------------------")


## Resets [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img] 
## variables and animations when a level is loaded.[br]
## - Calls [method GameData._ability_var_reset].[br]
## - Sets [member tile_slots][lb] [rb] and [member collisions][lb] [rb] to [code]null[/code].[br]
## - Sets [member slots][lb] [rb] animation to [color=#F3DB00]"default"[/color].[br]
## - Sets [member ring] and [member belt] to [color=F3DB00]"off"[/color] and [color=F3DB00]"idle"[/color], respectively.
##
func _reset() -> void:
	ring.play("Off")
	belt.play("Belt Idle")
	GameData._ability_var_reset()
	for i in 5:
		tile_slots[i] = null
		collisions[i] = null
		slots[i].play("default")
	
	
