extends Control
@onready var main_menu: Control = $"../MainMenu"
@onready var pause_menu: Control = $"../PauseMenu"

@onready var menu_open_sfx: SFXControl = $MenuOpenSFX


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visibility_changed.connect(on_visibility_changed)


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel") and visible:
		_on_back_button_pressed()


func _on_back_button_pressed() -> void:
	#menu_open_sfx.play()
	SettingsSignalBus.emit_set_settings_dictionary(SettingsContainer.create_storage_dictionary())
	
	if GameData.menu_name == "MainMenu":
		main_menu.visible = true
		visible = false
	elif GameData.menu_name == "PauseMenu":
		get_tree().paused = true
		pause_menu.visible = true
		GameData.can_pause = true
		visible = false
	

func on_visibility_changed() -> void:
	if visible:
		menu_open_sfx.play()
