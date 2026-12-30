@icon("res://Assets/Icons/Player Icon.png")
class_name Player
extends CharacterBody2D
## Class for the [b]Player[/b] [img width=32]res://Assets/Icons/Player Icon.png[/img].

#region - Child Nodes

## The [u]upward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_up: RayCast2D = $DashRay/UpDash
## The [u]downward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_down: RayCast2D = $DashRay/DownDash
## The [u]leftward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_left: RayCast2D = $DashRay/LeftDash
## The [u]rightward[/u]-pointing [RayCast2D] for a [b]Dash[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var dr_right: RayCast2D = $DashRay/RightDash

@onready var movement: MovementComponent = $MovementComponent
@onready var ability_component: Ability = $AbilityComponent
@onready var animation_component: PlayerAnimation = $AnimationComponent

var detectable: bool = true

#endregion

signal HUD_use_ability
signal send_camera(cam: Camera2D)


func _ready() -> void:
	pass
	#tree_entered.connect(_on_tree_entered)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ability") and Ability.ability_count > 0 and Ability.use_ability_key:
		ability_component._on_activate_ability()
		HUD_use_ability.emit()
	
	if Input.is_action_just_pressed("discard_ability") and Ability.ability_count > 0 and Ability.use_ability_key:
		ability_component._on_discard_ability()
		HUD_use_ability.emit()


func _on_tree_entered() -> void:
	var temp = get_parent()
	var camera = temp.get_node_or_null("Camera2D")
	if camera:
		send_camera.emit(camera)
