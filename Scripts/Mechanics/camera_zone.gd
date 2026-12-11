class_name CameraZone
extends Area2D

@export_custom(PROPERTY_HINT_NONE, "suffix:px")
var checkpoint_position: Vector2

@export_category("Custom Camera Settings")
@export var camera_2d: Camera2D
@export_custom(PROPERTY_HINT_LINK, "suffix:px")
var camera_zoom: Vector2 = Vector2(1.0, 1.0)

var camera_next_position


func _ready() -> void:
	if !camera_2d:
		camera_2d = get_parent().get_parent().get_node_or_null("Camera2D")
	
	body_entered.connect(_on_body_entered)
	
	#camera_default_position = camera_2d.position
	#camera_default_zoom = camera_2d.zoom

func _on_body_entered(body: Node2D) -> void:
	if body is Player: # and body.detectable:
		camera_2d.position = position
		camera_2d.zoom = camera_zoom
		EventBus.emit_on_camera_zone_entered(checkpoint_position)
