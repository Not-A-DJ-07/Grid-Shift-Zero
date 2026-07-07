extends Node2D
@onready var belt: AnimatedSprite2D = $Belt

@onready var slot_5: AnimatedSprite2D = $"Slots/Slot 5"
@onready var slot_4: AnimatedSprite2D = $"Slots/Slot 4"
@onready var slot_3: AnimatedSprite2D = $"Slots/Slot 3"
@onready var slot_2: AnimatedSprite2D = $"Slots/Slot 2"
@onready var slot_1: AnimatedSprite2D = $"Slots/Slot 1"

@onready var ring: AnimatedSprite2D = $Ring

signal ability_player(dash_index: int)
signal ability_indicate(can_play: bool)

# Static Array (Values set in ready and don't change)
var slots = [null, null, null, null, null]

# Dynamic Arrays (Depenedent on obtained abilities)
var tile_slots = [null, null, null, null, null]
var collisions = [null, null, null, null, null]

func _ready() -> void:
	slots = [slot_1, slot_2, slot_3, slot_4, slot_5]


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
	print(GameData.ability_count)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ability") and GameData.ability_count > 0 and GameData.use_ability_key:
		ability_player.emit()
		GameData.use_ability_key = false
		
		GameData.ability_count -= 1
		print("Ability Count: %s" % GameData.ability_count)
		tile_slots[0].play("tile_enable")
		
		GameData.temp_col_store = collisions[0]
		
		belt.play("Belt Move")
		
		for i in 5:
			print ( "Pre Slot %s: %s" % [i, GameData.abilities[i]])
			if GameData.abilities[i] != null:
				slots[i].play("Move A%s - %s" % [i+1, GameData.abilities[i]])
		
		
		for i in 5:
			if i + 1 < 5:
				tile_slots[i] = tile_slots[i + 1]
				GameData.abilities[i] = GameData.abilities[i + 1]
				collisions[i] = collisions[i + 1]
			else:
				tile_slots[i] = null
				GameData.abilities[i] = null
				collisions[i] = null
		
		
		
		ring.play("Use Ability")
		await ring.animation_finished
		if GameData.ability_count == 0:
			ring.play_backwards("Turn On")
		else:
			ring.play("On")
			
		for i in 5:
			print ( "Post Slot %s: %s" % [i, GameData.abilities[i]])
			if GameData.abilities[i] != null:
				slots[i].play("Set A%s - %s" % [i+1, GameData.abilities[i]])
			else:
				slots[i].play("default")
		print("--------------------------------------")


func _reset() -> void:
	ring.play("Off")
	belt.play("Belt Idle")
	GameData._ability_var_reset()
	for i in 5:
		tile_slots[i] = null
		collisions[i] = null
		slots[i].play("default")
	
	
