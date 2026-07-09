class_name GameData
extends RefCounted
## Project-wide variables and functions.[br]
## Used for the following:[br]
## - Abilities[br]
## - And (eventually) more...


#region - Ability Management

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
