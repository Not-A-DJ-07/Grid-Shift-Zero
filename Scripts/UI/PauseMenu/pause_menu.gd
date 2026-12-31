extends Control

@onready var main_menu: Control = $"../MainMenu"
@onready var options_menu: Control = $"../OptionsMenu"
@onready var v_box_container: VBoxContainer = $VBoxContainer
@onready var menu_open_sfx: SFXControl = $MenuOpenSFX
@onready var button_sfx: SFXControl = $ButtonSFX
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var quit_dialog: Control = $QuitDialog

var buttons: Array

signal scene_change(volume: float)
signal resume
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visibility_changed.connect(on_visibility_changed)
	
	
	for button in v_box_container.get_children():
		buttons.append(button)
	
	await get_tree().process_frame
	visible = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and GameData.can_pause and !quit_dialog.visible:
		if get_tree().paused:
			visible = false
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		else:
			menu_open_sfx.play()
			visible = true
			get_tree().paused = true
			animation_player.play("open_pause")
			await animation_player.animation_finished
	
	if visible:
		if event.is_action_pressed("controller_cancel") and visible and !quit_dialog.visible:
			print("Controller Cancel")
			visible = false
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		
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


func _on_resume_button_pressed() -> void:
	button_sound()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	resume.emit(-12.0)
	visible = false
	get_tree().paused = false
	

func _on_restart_level_button_pressed() -> void:
	button_sound()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var main = get_parent().get_parent()
	visible = false
	get_tree().paused = false
	
	scene_change.emit(-80.0)
	await main._load_level(main.current_level_uid, false)
	
	#get_tree().reload_current_scene()


func _on_options_button_pressed() -> void:
	GameData.menu_name = "PauseMenu"
	visible = false
	options_menu.visible = true
	GameData.can_pause = false
	


func _on_main_menu_button_pressed() -> void:
	button_sound()
	scene_change.emit(-80.0)
	
	SaveLoad.save_game()
	
	var main = get_parent().get_parent()
	
	var start = main.get_node_or_null("Menus")
	start = start.get_node_or_null("MainMenu")
	var level = main.get_node_or_null("LevelRoot")
	var hud = main.get_node("HUD").get_node("Ability HUD")
	var hud_text = $"../../HUD/TriggerHUDLabel"
	#var module_icons = $"../../HUD/ModuleHUDLabel"
	
	#module_icons.visible = false
	hud_text.visible = false
	hud.visible = false
	if start and level:
		visible = false
		get_tree().paused = false
		level.queue_free()
		
		
		start.visible = true
	GameData.can_pause = false


func _on_quit_button_pressed() -> void:
	button_sound()
	SaveLoad.save_game()
	quit_dialog.visible = true

func _on_level_select_button_pressed() -> void:
	if GameData.current_level != FilePaths.LEVEL_PATHS.level_select:
		SaveLoad.save_game()
		var main = get_parent().get_parent()
		button_sound()
		visible = false
		_on_resume_button_pressed()
		await main._load_level(FilePaths.LEVEL_PATHS.level_select, false)

func _on_save_button_pressed() -> void:
	SaveLoad.save_game()



func button_sound() -> void:
	button_sfx.random_pitch()
	button_sfx.play()


func on_visibility_changed() -> void:
	if visible:
		if GameData.current_level == FilePaths.LEVEL_PATHS.level_select:
			$VBoxContainer/LevelSelectButton.disabled = true
		else:
			$VBoxContainer/LevelSelectButton.disabled = false
		
		menu_open_sfx.play()
		$VBoxContainer/ResumeButton.grab_focus()


func _on_focus_entered() -> void:
	$VBoxContainer/QuitButton.grab_focus()
