extends Control


@onready var button_sfx: SFXControl = $ButtonSFX
@onready var module_hud_label: RichTextLabel = $VBoxContainer/ModuleHUDLabel
@onready var v_box_container: VBoxContainer = $VBoxContainer
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var quit_dialog: Control = $QuitDialog

var buttons: Array
var main: Node2D

signal scene_change(volume: float)


func _ready() -> void:
	visibility_changed.connect(on_visibility_changed)
	main = get_node("/root/Main")
	
	for button in v_box_container.get_children():
		if button is Button:
			buttons.append(button)
	animation_player.play("results_screen")

func _input(event: InputEvent) -> void:
	if visible:
		if event is InputEventMouseMotion and not event.relative.is_zero_approx():
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			#v_box_container.grab_focus()
			
			for button in buttons:
				button.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_ENABLED
				if button.has_focus():
					v_box_container.grab_focus()
			
			
		
		if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_down") \
		or Input.is_action_just_pressed("ui_right") or Input.is_action_just_pressed("ui_left"):
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			for button in buttons:
				button.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED


func on_retry_button_pressed() -> void:
	button_sound()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	#var main = get_node("/root/Main")
	visible = false
	get_tree().paused = false
	
	scene_change.emit(-80.0)
	await main._load_level(main.current_level_uid, false) # Hardcoded, fix later PLEASE
	


func on_main_menu_button_pressed() -> void:
	scene_change.emit(-80.0)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	button_sound()
	
	var start = main.get_node_or_null("Menus")
	start = start.get_node_or_null("MainMenu")
	var level = main.get_node_or_null("LevelRoot")
	var hud = main.get_node("HUD").get_node("Ability HUD")
	var hud_text = $"../../HUD/TriggerHUDLabel"
	var module_icons = $"../PauseMenu/ModuleHUDLabel"
	
	module_icons.visible = false
	hud_text.visible = false
	hud.visible = false
	if start and level:
		visible = false
		get_tree().paused = false
		level.queue_free()
		
		
		start.visible = true
	GameData.can_pause = false


func _on_level_select_button_pressed() -> void:
	button_sound()
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	await main._load_level(FilePaths.LEVEL_PATHS.level_select, false)


func on_quit_button_pressed() -> void:
	button_sound()
	quit_dialog.visible = true
	

func button_sound() -> void:
	button_sfx.random_pitch()
	button_sfx.play()


func on_visibility_changed() -> void:
	#var main = get_node("/root/Main")
	var hud = main.get_node("HUD").get_node("Ability HUD")
	var hud_text = $"../../HUD/TriggerHUDLabel"
	var module_icons = $"../PauseMenu/ModuleHUDLabel"
	
	module_icons.visible = false
	hud_text.visible = false
	hud.visible = false
	
	module_hud_label.collected_module()
	#module_hud_label.set_text_tween(0.0, 1.0, 0.5)
	if visible:
		$VBoxContainer/RetryButton.grab_focus()
	


func _on_focus_entered() -> void:
	$VBoxContainer/QuitButton.grab_focus()
