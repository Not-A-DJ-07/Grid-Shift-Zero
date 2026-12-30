class_name PlayerAnimation
extends Node

@export var animated_sprite: AnimatedSprite2D

@onready var activate_sfx: SFXControl = $ActivateSFX
@onready var discard_sfx: SFXControl = $DiscardSFX

var default_activate_volume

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
## [SpriteFrames] for the Destroy ability.
const DESTROY = preload("res://Assets/Animations/Player/Player Destroy.tres")
## [SpriteFrames] for reaching the Goal.
const GOAL = preload("res://Assets/Animations/Player/Player Goal.tres")

## An [Array] that holds the ability [SpriteFrames].
var ability_frames: Array[SpriteFrames] = [OMNI, NODE_U, NODE_D, NODE_L, NODE_R, AXIS_H, AXIS_V, DESTROY]
#endregion

func _ready() -> void:
	default_activate_volume = activate_sfx.volume_db


func _set_sprite_frames():
	animated_sprite.sprite_frames = ability_frames[Ability.abilities[0]]

## Sets the [SpriteFrames] of [member animated_sprite] relative to [member GameData.abilities][lb] [rb].[br]
## Plays "indicate_ability" animation when called and [code]run == true[/code].
func _set_indicate_anim() -> void:
	_set_sprite_frames()
	animated_sprite.play("indicate_ability")

func _power_up():
	if activate_sfx.volume_db != default_activate_volume:
		activate_sfx.volume_db = default_activate_volume
	
	activate_sfx.play()
	animated_sprite.play("power_up")
	await animated_sprite.animation_finished

func _dash():
	# Animation control
	if animated_sprite.sprite_frames != DESTROY and animated_sprite.sprite_frames != GOAL:
		animated_sprite.play("activate_start")
		await animated_sprite.animation_finished
		if animated_sprite.animation != "activate_start":
			pass
		else:
			animated_sprite.play("activate_loop")

func _destroy():
	# Animation Control
	animated_sprite.play("activate")
	await animated_sprite.animation_finished

func on_goal() -> void:
	animated_sprite.sprite_frames = GOAL
	animated_sprite.play("get_goal")


func _discard():
	discard_sfx.play()
	animated_sprite.play("discard_ability")
	await animated_sprite.animation_finished
	
	if Ability.ability_count > 0:
		_set_indicate_anim()
	else:
		animated_sprite.play("default")


func _reset():
	if activate_sfx.playing:
		create_tween().tween_property(activate_sfx, "volume_db", -80.0, 0.5)
		#activate_sfx.stop()
	# Animation control
	animated_sprite.play("power_down")
	await animated_sprite.animation_finished
	if Ability.ability_count > 0:
		_set_indicate_anim()
	else:
		animated_sprite.play("default")
