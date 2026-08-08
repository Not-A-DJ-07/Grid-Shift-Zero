@icon("uid://dwhq8ad6wqa70")
class_name TeleporterTile
extends Area2D


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var tutorial_label: Label = $TutorialLabel

@export_category("Teleporter Settings")
@export var connected_teleporter: TeleporterTile

enum Pulse {IN, OUT}
@export var pulse_style: Pulse = Pulse.OUT
@export var can_pulse: bool = false

var player: Player


func _ready() -> void:
	if can_pulse:
		get_pulse_style()
	
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	connected_teleporter.ready.connect(on_connected_teleporter_ready)
	
	


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and !collision_shape.disabled and !connected_teleporter.collision_shape.disabled:
		player.movement.can_move = false
		player.detectable = false
		
		
		var mod_tween = create_tween().tween_property(player, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.25)
		await mod_tween.finished
		player.movement.sprite_node_pos_tween.kill()
		
		var pos_tween = create_tween().tween_property(player, "global_position", connected_teleporter.global_position, 0.15)
		await pos_tween.finished
		
		player.detectable = true
		player.animation_component.animated_sprite.global_position = player.global_position
		
		mod_tween = create_tween().tween_property(player, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.5)
		await mod_tween.finished
		
		#player.global_position = connected_teleporter.global_position
		player.movement.can_move = true


func on_body_entered(body: Node2D) -> void:
	player = body
	if SettingsContainer.tutorial_set == true:
		tutorial_label.visible = true
		tutorial_label.set_tween(0.0, 1.0, 0.25)


func on_body_exited(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		await tutorial_label.set_tween(1.0, 0.0, 0.25)
		tutorial_label.visible = false


func get_pulse_style() -> void:
	if can_pulse:
		match pulse_style:
			Pulse.IN:
				animated_sprite.play_backwards("pulse_out")
			Pulse.OUT:
				animated_sprite.play("pulse_out")


func on_connected_teleporter_ready() -> void:
	if !collision_shape.disabled:
		connected_teleporter.animated_sprite.play("tile_on")
	else:
		get_pulse_style()


func on_trigger_activate() -> void:
	animated_sprite.play("tile_enable")
	await animated_sprite.animation_finished
	collision_shape.disabled = false
	if !connected_teleporter.collision_shape.disabled:
		can_pulse = true
		get_pulse_style()
		connected_teleporter.can_pulse = true
		connected_teleporter.get_pulse_style()
