## Control script for HUD and ability functionality, and animations for:[br]
## - [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img][br]
## - [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img][br]
## - Ability Tiles:[br]
## |  - [b]Dash Tiles[/b]  [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img][br]
@icon("res://Assets/Icons/HUD Ring Icon.png")
class_name AbilityHUD
extends Node2D

@onready var ability_text: RichTextLabel = $"../AbilityText"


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
func _HUD_get_ability(ability_index: int) -> void:
	if Ability.ability_count == 1:
		ring.play("Turn On")
		
		if SettingsContainer.tutorial_set == true:
			ability_text.visible = true
		ability_text._set_tween(0.0, 1.0, 0.5)
	
	if Ability.ability_count < 6:
		slots[Ability.ability_count - 1].play("Get A%s - %s" % [Ability.ability_count, ability_index])
		set_anim()
		
		#await slots[Ability.ability_count - 1].animation_finished
		#slots[Ability.ability_count - 1].play("Set A%s - %s" % [Ability.ability_count, ability_index])


func move_anim(abilities: Array):
	belt.play("Belt Move")
	for i in 5:
		# Play "Move" animations
		if abilities[i] != null:
			#if slots[i].is_playing():
			#	await slots[i].animation_finished
			slots[i].play("Move A%s - %s" % [i+1, abilities[i]])
		else:
			slots[i].play("default")
	set_anim()
	

# Tentatively Works
func set_anim():
	var abilities = Ability.abilities
	for i in 5:
		# Play "Set" animations
		if abilities[i] != null:
			if slots[i].is_playing():
				await slots[i].animation_finished
				
			# Secondary check due to weird timing with the await
			if abilities[i] == null:
				slots[i].play("default")
			else:
				slots[i].play("Set A%s - %s" % [i+1, abilities[i]])
		else:
			slots[i].play("default")


func _HUD_use_ability() -> void:
	#if Input.is_action_just_pressed("ability") and Ability.ability_count > 0 and Ability.use_ability_key:
	await ability_text._set_tween(1.0, 0.0, 0.1)
	if ability_text.visible:
		ability_text.visible = false
	
	# Ring animation control
	ring.play("Use Ability")
	await ring.animation_finished
	if Ability.ability_count == 0:
		ring.play_backwards("Turn On")
	else:
		ring.play("On")
	
	
	if Ability.ability_count > 0 and SettingsContainer.tutorial_set:
		ability_text.visible = true
		ability_text._set_tween(0.0, 1.0, 0.5)
	#print("--------------------------------------")


## Resets [b]Ability HUD[/b] [img width=93]res://Assets/Icons/Ability HUD Icon.png[/img] 
## variables and animations when a level is loaded.[br]
## - Sets [member ring] and [member belt] to [color=F3DB00]"off"[/color] and [color=F3DB00]"idle"[/color], respectively.
##
func _reset() -> void:
	ring.play("Off")
	belt.play("Belt Idle")
	for i in 5:
		slots[i].play("default")
	
	


func _on_visibility_changed() -> void:
	if ability_text.visible:
		ability_text.visible = false
