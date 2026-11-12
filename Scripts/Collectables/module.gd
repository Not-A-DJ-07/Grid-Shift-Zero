@icon("res://Assets/Icons/Module Icon.png")
class_name Module
extends Area2D

@export var item_id: String = ""

@onready var collected_sfx: SFXControl = $CollectedSFX

signal module_collected()

func _ready() -> void:
	body_entered.connect(on_body_entered)
	if SaveLoad.save_data["collected_modules"].has(item_id):
		print("found it")
		EventBus.emit_on_module_collected()
		queue_free()


func on_body_entered(body: Node2D) -> void:
	if body is Player:
		collected_sfx.play()
		create_tween().tween_property(self, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.35)
		module_collected.emit()
		# Save the collected module
		SaveLoad.save_data.collected_modules.append(item_id)
		SaveLoad.save_game()
		await collected_sfx.finished
		queue_free()
