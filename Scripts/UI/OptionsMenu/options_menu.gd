extends CanvasLayer
@onready var main_menu: Control = $"../Menus/MainMenu"
@onready var pause_menu: CanvasLayer = $"../PauseMenu"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel") and visible:
		_on_back_button_pressed()

func _on_back_button_pressed() -> void:
	SettingsSignalBus.emit_set_settings_dictionary(SettingsContainer.create_storage_dictionary())
	
	if GameData.menu_name == "MainMenu":
		main_menu.visible = true
		visible = false
	elif GameData.menu_name == "PauseMenu":
		get_tree().paused = true
		pause_menu.visible = true
		GameData.can_pause = true
		visible = false
	
