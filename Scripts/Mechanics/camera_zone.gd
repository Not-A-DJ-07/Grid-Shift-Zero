class_name CameraZone
extends Area2D

@export_custom(PROPERTY_HINT_NONE, "suffix:px")
var checkpoint_position: Vector2

@export_category("Custom Camera Settings")
@export var camera_2d: Camera2D
@export_custom(PROPERTY_HINT_LINK, "suffix:px")
var camera_zoom: Vector2 = Vector2(1.0, 1.0)
@export var dynamic_zoom: bool = false
@export var zone_priority: int = 0

static var zoom_tween: Tween
static var position_tween: Tween
var zoom_time: float = 0.5


# Shared list of currently active camera zones
static var active_zones: Array[CameraZone] = []



func _ready() -> void:
	if !camera_2d:
		camera_2d = get_parent().get_parent().get_node_or_null("Camera2D")
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if !active_zones.has(self):
			active_zones.append(self)
		
		update_camera()

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		active_zones.erase(self)
		update_camera()

static func get_current_zone() -> CameraZone:
	var current_zone: CameraZone = null
	
	for zone in active_zones:
		if !is_instance_valid(zone):
			continue
		
		if current_zone == null or zone.zone_priority > current_zone.zone_priority:
			current_zone = zone
	
	
	return current_zone


func update_camera() -> void:
	var current_zone = get_current_zone()
	var zoom_out:= false
	
	if current_zone == null:
		return
	
	if zoom_tween and zoom_tween.is_running():
		zoom_tween.kill()
	
	if position_tween and position_tween.is_running():
		position_tween.kill()
	
	
	
	if current_zone.dynamic_zoom:
		if current_zone.camera_zoom < camera_2d.zoom:
			camera_2d.position_smoothing_speed = 4.0
			zoom_out = true
		else:
			camera_2d.position_smoothing_speed = 5.0
		
		
		if camera_2d.zoom != current_zone.camera_zoom:
			zoom_tween = create_tween()
			zoom_tween.tween_property(
				camera_2d, 
				"zoom", 
				current_zone.camera_zoom, 
				zoom_time
			).set_trans(Tween.TRANS_LINEAR)
			
			if !zoom_out:
				camera_2d.position = current_zone.position
			else:
				position_tween = create_tween()
				position_tween.tween_property(
					camera_2d,
					"position",
					current_zone.position,
					zoom_time
				)
			
	else:
		camera_2d.zoom = current_zone.camera_zoom
		camera_2d.position = current_zone.position
	
	
	
	EventBus.emit_on_camera_zone_entered(checkpoint_position)


#func _on_body_entered(body: Node2D) -> void:
#	if body is Player:
#		if camera_zoom < camera_2d.zoom:
#			zoom_time = 0.1
#		else:
#			zoom_time = 0.5
#		
#		if dynamic_zoom and camera_2d.zoom != camera_zoom:
#			zoom_tween = create_tween()
#			zoom_tween.tween_property(camera_2d, "zoom", camera_zoom, zoom_time)
#		elif !dynamic_zoom:
#			camera_2d.zoom = camera_zoom
#		camera_2d.position = position
#		
#		EventBus.emit_on_camera_zone_entered(checkpoint_position)
#
#func _on_body_exited(body: Node2D) -> void:
#	if body is Player:
#		if zoom_tween and zoom_tween.is_valid():
#			zoom_tween.kill()
