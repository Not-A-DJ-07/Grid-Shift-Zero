@icon("res://Assets/Icons/Module Icon.png")
class_name Module
extends Area2D

@export var item_id: String = "level_module"
@export var particles: GPUParticles2D = null

@onready var collected_sfx: SFXControl = $CollectedSFX

var can_collect: bool = true

signal module_collected()

func _ready() -> void:
	body_entered.connect(on_body_entered)
	if SaveLoad.save_data["collected_modules"].has(item_id):
		EventBus.emit_on_module_collected()
		queue_free()


func on_body_entered(body: Node2D) -> void:
	if body is Player and can_collect:
		can_collect = false
		play_one_shot()
		collected_sfx.play()
		create_tween().tween_property($AnimatedSprite2D, "self_modulate", Color(0.0, 0.0, 0.0, 0.0), 0.35)
		module_collected.emit()
		# Save the collected module
		if !SaveLoad.save_data["collected_modules"].has(item_id):
			SaveLoad.save_data.collected_modules.append(item_id)
			SaveLoad.save_game()
		await collected_sfx.finished
		queue_free()


func play_one_shot() -> void:
	if particles == null:
		return
	
	particles.restart()
	particles.emitting = true
