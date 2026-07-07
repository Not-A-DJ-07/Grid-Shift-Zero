class_name GameData
extends RefCounted

# Ability Management
static var ability_count: int = 0
static var use_interact_key: bool = true
static var use_ability_key: bool = true
static var abilities = [null, null, null, null, null]
static var temp_col_store: CollisionShape2D

static func _ability_var_reset() -> void:
	ability_count = 0
	use_interact_key = true
	use_ability_key = true
	temp_col_store = null
	for i in 5:
		abilities[i] = null
