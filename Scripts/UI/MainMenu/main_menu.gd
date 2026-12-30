extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var options_menu: Control = $"../OptionsMenu"

@onready var v_box_container: VBoxContainer = $MarginContainer/HBoxContainer/VBoxContainer
@onready var timer: Timer = $Timer

# Buttons
@onready var play_button: Button = $MarginContainer/HBoxContainer/PlayButtonControl/PlayButton
@onready var options_button: Button = $MarginContainer/HBoxContainer/VBoxContainer/ButtonControl/ButtonContainer/OptionsButton
@onready var quit_button: Button = $MarginContainer/HBoxContainer/VBoxContainer/ButtonControl/ButtonContainer/QuitButton
@onready var main_menu_music: AudioStreamPlayer = $MainMenuMusic

@onready var button_sfx: SFXControl = $ButtonSFX

@onready var start_sfx: SFXControl = $StartSFX
@onready var quit_dialog: Control = $QuitDialog


var buttons: Array
var volume

signal play(volume: float)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_player.play("open")
	v_box_container.grab_focus()
	GameData.can_pause = false
	#get_viewport().size = DisplayServer.screen_get_size()
	#print(get_viewport().size)
	
	buttons.append(play_button)
	buttons.append(options_button)
	buttons.append(quit_button)
	# Get audio to not come in in the beginning
	volume = main_menu_music.volume_db
	


func _on_play_button_pressed() -> void:
	play_button.disabled = true
	start_sfx.play()
	play.emit(-80.0)
	var temp = get_parent().get_parent()
	animation_player.play("start")
	create_tween().tween_property(main_menu_music, "volume_db", -80, 0.5)
	
	
	#Add animations instead
	await temp._load_level(FilePaths.LEVEL_PATHS.level_select, false)
	Input.mouse_mode = Input.MouseMode.MOUSE_MODE_HIDDEN
	visible = false
	animation_player.play("RESET")
	play_button.disabled = false

func _on_options_button_pressed() -> void:
	if options_menu:
		GameData.menu_name = "MainMenu"
		visible = false
		options_menu.visible = true
		Input.mouse_mode = Input.MouseMode.MOUSE_MODE_VISIBLE
	

func _on_quit_button_pressed() -> void:
	button_sfx.random_pitch()
	button_sfx.play()
	quit_dialog.visible = true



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
			

func _on_visibility_changed() -> void:
	if visible:
		if animation_player:
			animation_player.play("open")
		if v_box_container:
			v_box_container.grab_focus()
		if main_menu_music and !main_menu_music.playing:
			main_menu_music.play()
	else:
		if main_menu_music.volume_db != volume:
			main_menu_music.stop()
			main_menu_music.volume_db = volume
		for button in v_box_container.get_children():
			if button is Button:
				button.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_ENABLED


func _on_timer_timeout() -> void:
	main_menu_music.play()


func _on_focus_entered() -> void:
	quit_button.grab_focus()
