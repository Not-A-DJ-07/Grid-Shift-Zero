extends CharacterBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


var TILE_SIZE: Vector2 = Vector2(16, 16)
var sprite_node_pos_tween: Tween
var move = 1

signal can_dash


func _physics_process(_delta: float) -> void:
	if !sprite_node_pos_tween or !sprite_node_pos_tween.is_running():
		if Input.is_action_pressed("up"):
			if $DashRay/UpDash.enabled and !$DashRay/UpDash.is_colliding():
				_move(Vector2(0, -1 * move))
				_reset_movement()
			elif !$BaseRay/Up.is_colliding():
				_move(Vector2(0, -1))
		
		
		elif Input.is_action_pressed("down"):
			if $DashRay/DownDash.enabled and !$DashRay/DownDash.is_colliding():
				_move(Vector2(0, move))
				_reset_movement()
			elif !$BaseRay/Down.is_colliding():
				_move(Vector2(0, 1))
		
		
		elif Input.is_action_pressed("left"):
			if $DashRay/LeftDash.enabled and !$DashRay/LeftDash.is_colliding():
				_move(Vector2(-1 * move, 0))
				_reset_movement()
			elif !$BaseRay/Left.is_colliding():
				_move(Vector2(-1, 0))
		
		
		elif Input.is_action_pressed("right"):
			if $DashRay/RightDash.enabled and !$DashRay/RightDash.is_colliding():
				_move(Vector2(move, 0))
				_reset_movement()
			elif !$BaseRay/Right.is_colliding():
				_move(Vector2(1, 0))
		


func _move(dir: Vector2):
	global_position += dir * TILE_SIZE
	$AnimatedSprite2D.global_position -= dir * TILE_SIZE
	
	if sprite_node_pos_tween:
		sprite_node_pos_tween.kill()
	sprite_node_pos_tween = create_tween()
	sprite_node_pos_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	sprite_node_pos_tween.tween_property($AnimatedSprite2D, "global_position", global_position, 0.185).set_trans(Tween.TRANS_SINE)


func _on_power_up_get_dash() -> void:
	animated_sprite.play("power_up")


func _on_power_up_use_dash() -> void:
	move = 2
	can_dash.emit()
	
	$DashRay/UpDash.enabled = true
	$DashRay/DownDash.enabled = true
	$DashRay/LeftDash.enabled = true
	$DashRay/RightDash.enabled = true
	
	animated_sprite.play("activate")
	await animated_sprite.animation_finished
	

func _reset_movement():
	can_dash.emit()
	move = 1
	
	$DashRay/UpDash.enabled = false
	$DashRay/DownDash.enabled = false
	$DashRay/LeftDash.enabled = false
	$DashRay/RightDash.enabled = false
	
	animated_sprite.play("power_down")
	await animated_sprite.animation_finished
	animated_sprite.play("default")
