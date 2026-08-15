@icon("uid://dwhq8ad6wqa70")
class_name TeleporterTile
extends Area2D


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var tutorial_label: Label = $TutorialLabel

# Sound Effects
@onready var teleport_sfx: SFXControl = $TeleportSFX
@onready var interact_sfx: SFXControl = $InteractSFX


@export_category("Teleporter Settings")
#@export var connected_teleporter: TeleporterTile
@export var teleport_target: Node2D

enum Pulse {IN, OUT}
@export var pulse_style: Pulse = Pulse.OUT
#@export var can_pulse: bool = false

var player: Player
var can_interact: bool = true
var alt_palette = preload("res://Assets/Palettes/Teleporter/Alt Teleporter Palette.png")
@export var current_camera_zone: CameraZone

# Experimenting with teleport beam
var beam_color = Color("d4baf5")
var beam_duration: float = 0.5
var beam_width: float = 20.0


signal teleporter_enabled


func _ready() -> void:
	if teleport_target is not TeleporterTile:
		get_pulse_style()
		var mat = material as ShaderMaterial
		if mat:
			mat.set_shader_parameter("new_palette", alt_palette)
	
	if teleport_target is TeleporterTile:
		teleport_target.teleporter_enabled.connect(on_teleporter_enabled)
	
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	on_trigger_activate()


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and has_overlapping_bodies() and !collision_shape.disabled and can_interact:
		spawn_beam()
		teleport_player()


func teleport_player() -> void:
	if teleport_target is TeleporterTile and teleport_target.collision_shape.disabled:
		return
	else:
		can_interact = false
		interact_sfx.play()
		player.movement.can_move = false
		#player.detectable = false
		
		
		var mod_tween = create_tween().tween_property(player, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.15)
		await mod_tween.finished
		#player.visible = false
		
		player.movement.sprite_node_pos_tween.kill()
		
		var pos_tween = create_tween().tween_property(player, "global_position", teleport_target.global_position, 0.15)
		await pos_tween.finished
		#player.global_position = teleport_target.global_position
		
		#spawn_beam()
		teleport_sfx.random_pitch()
		teleport_sfx.play()
		
		
		#player.detectable = true
		player.animation_component.animated_sprite.global_position = player.global_position
		
		#player.visible = true
		mod_tween = create_tween().tween_property(player, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.25)
		await mod_tween.finished
		
		player.movement.can_move = true
		can_interact = true

func get_pulse_style() -> void:
	match pulse_style:
		Pulse.IN:
			animated_sprite.play("pulse_in")
		Pulse.OUT:
			animated_sprite.play("pulse_out")

func spawn_beam() -> void:
	var beam = Line2D.new()
	beam.width = beam_width
	beam.default_color = beam_color
	beam.begin_cap_mode = Line2D.LINE_CAP_ROUND
	beam.end_cap_mode = Line2D.LINE_CAP_ROUND
	beam.z_index = -1
	
	
	#beam.add_point(to_local(global_position))
	#beam.add_point(to_local(teleport_target.global_position))
	get_tree().current_scene.add_child(beam)
	
	beam.add_point(global_position)
	beam.add_point(teleport_target.global_position)
	
	
	var tween := create_tween()
	tween.tween_property(beam, "modulate:a", 0.0, beam_duration)
	tween.tween_callback(beam.queue_free)


func on_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body
	
	
	# Tutorial Text
	if SettingsContainer.tutorial_set == true and can_interact:
		tutorial_label.visible = true
		tutorial_label.set_tween(0.0, 1.0, 0.25)

func on_body_exited(_body: Node2D) -> void:
	if SettingsContainer.tutorial_set == true:
		await tutorial_label.set_tween(1.0, 0.0, 0.25)
		tutorial_label.visible = false

func on_teleporter_enabled() -> void:
	if !collision_shape.disabled:
		get_pulse_style()


## Called by the Trigger Tile and _ready() function
func on_trigger_activate() -> void:
	if animated_sprite.animation != "tile_on":
		animated_sprite.play("tile_enable")
	await animated_sprite.animation_finished
	collision_shape.disabled = false
	teleporter_enabled.emit()
	
	if teleport_target is not TeleporterTile:
		get_pulse_style()
	else:
		if !teleport_target.collision_shape.disabled:
			get_pulse_style()
