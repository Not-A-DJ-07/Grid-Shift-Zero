@icon("res://Assets/Icons/Module Icon.png")
class_name Module
extends Area2D

@onready var collected_sfx: SFXControl = $CollectedSFX

signal module_collected

func _ready() -> void:
	body_entered.connect(on_body_entered)


func on_body_entered(body: Node2D) -> void:
	if body is Player:
		collected_sfx.play()
		create_tween().tween_property(self, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.35)
		module_collected.emit()
		await collected_sfx.finished
		queue_free()
