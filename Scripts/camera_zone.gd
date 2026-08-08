class_name CameraZone
extends Area2D

@export_category("Custom Camera Settings")
@export var camera_2d: Camera2D
@export_custom(PROPERTY_HINT_LINK, "suffix:px")
var camera_zoom: Vector2 = Vector2(1.0, 1.0)

@export_category("Neighbor Areas")
@export var has_neighbors: bool = true

@export_group("Areas")
@export var area_up: Area2D
@export var area_down: Area2D
@export var area_left: Area2D
@export var area_right: Area2D


var camera_default_position
var camera_default_zoom
var camera_next_position

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	camera_default_position = camera_2d.position
	camera_default_zoom = camera_2d.zoom

func _on_body_entered(body: Node2D) -> void:
	if body is Player and body.detectable:
		camera_2d.position = position
		camera_2d.zoom = camera_zoom


func _on_body_exited(body: Node2D) -> void:
	var difference = body.global_position - global_position
	var to_neighbor: bool = false
	
	if has_neighbors:
		if abs(difference.x) > abs(difference.y):
			if difference.x > 0:
				if area_right:
					to_neighbor = true
			else:
				if area_left:
					to_neighbor = true
		else:
			if difference.y > 0:
				if area_down:
					to_neighbor = true
			else:
				if area_up:
					to_neighbor = true
	
	
	if !to_neighbor and body is Player:
		camera_2d.position = camera_default_position
		camera_2d.zoom = camera_default_zoom
	
