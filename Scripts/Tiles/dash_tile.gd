@tool
@icon("res://Assets/Icons/Dash Tile Icon.png")
## Script designed to control 
## [b]Dash Tiles[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img] 
## in tandem with the Ability Controller script.[br][br]
## [u]Abilities 0-6.[/u]
class_name DashTile
extends Area2D


## An [AnimatedSprite2D] that hold the animations for [b]Dash Tiles[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
## The [CollisionShape2D] for [b]Dash Tiles[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img].
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var tutorial_label: Label = $TutorialLabel
@onready var power_down_sfx: SFXControl = $PowerDownSFX

#region - Animation Preloads

const OMNI_ANIM = preload(FilePaths.ABILITY_TILE_ANIM_PATHS.omni)

## Preloads and stores the [SpriteFrames] for [color=f3db00]Node Dash[/color].
const NODE_U_ANIM = preload(FilePaths.ABILITY_TILE_ANIM_PATHS.node_up)
const NODE_D_ANIM = preload(FilePaths.ABILITY_TILE_ANIM_PATHS.node_down)
const NODE_L_ANIM = preload(FilePaths.ABILITY_TILE_ANIM_PATHS.node_left)
const NODE_R_ANIM = preload(FilePaths.ABILITY_TILE_ANIM_PATHS.node_right)

## Preloads and stores the [SpriteFrames] for [color=ccaa00]Axis Dash[/color].
const AXIS_H_ANIM = preload(FilePaths.ABILITY_TILE_ANIM_PATHS.axis_horz)
const AXIS_V_ANIM = preload(FilePaths.ABILITY_TILE_ANIM_PATHS.axis_vert)
#endregion


#region - Inspector
@export_category("Dash Type")

enum DashType {OMNI, NODE, AXIS}
@export var dash_type: DashType:
	set(value):
		dash_type = value
		notify_property_list_changed()


## Direction options for [color=f3db00]Node Dash[/color].
enum NodeDirections {UP, DOWN, LEFT, RIGHT}
## Determines [color=f3db00]Node Dash[/color] direction and [member dash_index].
@export var node_direction: NodeDirections = NodeDirections.RIGHT

## Direction options for [color=ccaa00]Axis Dash[/color].
enum AxisDirections {HORIZONTAL, VERTICAL}
## Determines [color=ccaa00]Axis Dash[/color] direction and [member dash_index].
@export var axis_direction: AxisDirections = AxisDirections.HORIZONTAL
#endregion


# Variables --------------------------
## 0 for [color=#ccbc00]Omni Dash[/color], 
## 1-4 (UDLR) for [color=f3db00]Node Dash[/color], 
## 5-6 (HV) for [color=ccaa00]Axis Dash[/color]. Adjacent to ability_index in other scripts.
var dash_index: int = 0
var dash_name: String

var text_color: Array[Color] = [Color("ecbc00"), Color("f3db00"), Color("ecaa00")]

# Signals ----------------------------
## Emitted when [b]Dash Tile[/b] [img width=32]res://Assets/Icons/Dash Tile Icon.png[/img] 
## is interacted with.
signal get_dash(dash_index: int, tile_id: AnimatedSprite2D, col_shape: CollisionShape2D)


# Inspector stuff
func _validate_property(property: Dictionary) -> void:
	if property.name == "node_direction" and dash_type != DashType.NODE:
		property.usage &= ~PROPERTY_USAGE_EDITOR
	if property.name == "axis_direction" and dash_type != DashType.AXIS:
		property.usage &= ~PROPERTY_USAGE_EDITOR


func _ready() -> void:
	# Connect Signals
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	
	# Determine dash type/index and sprite roation
	match dash_type:
		DashType.OMNI:
			dash_name = "Omni"
			tutorial_label.add_theme_color_override("font_color", text_color[0])
			animated_sprite.sprite_frames = OMNI_ANIM
		DashType.NODE:
			dash_name = "Node"
			tutorial_label.add_theme_color_override("font_color", text_color[1])
			match node_direction:
				NodeDirections.UP:
					dash_index = 1 
					animated_sprite.sprite_frames = NODE_U_ANIM
				NodeDirections.DOWN:
					dash_index = 2
					animated_sprite.sprite_frames = NODE_D_ANIM
				NodeDirections.LEFT:
					dash_index = 3
					animated_sprite.sprite_frames = NODE_L_ANIM
				NodeDirections.RIGHT:
					dash_index = 4
					animated_sprite.sprite_frames = NODE_R_ANIM
		
		DashType.AXIS:
			dash_name = "Axis"
			tutorial_label.add_theme_color_override("font_color", text_color[2])
			match axis_direction:
				AxisDirections.HORIZONTAL:
					dash_index = 5
					animated_sprite.sprite_frames = AXIS_H_ANIM
				AxisDirections.VERTICAL:
					dash_index = 6
					animated_sprite.sprite_frames = AXIS_V_ANIM


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and Ability.ability_count < 5 and !collision_shape.disabled:
		power_down_sfx.random_pitch()
		power_down_sfx.play()
		
		get_dash.emit(dash_index, animated_sprite, collision_shape)
		collision_shape.disabled = true
		
		animated_sprite.play("tile_disable")
		await animated_sprite.animation_finished
		

#region - Tutorial Label
func on_body_entered(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		tutorial_label.visible = true
		tutorial_label.set_tween(0.0, 1.0, 0.25)


func on_body_exited(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		await tutorial_label.set_tween(1.0, 0.0, 0.25)
		tutorial_label.visible = false
#endregion
