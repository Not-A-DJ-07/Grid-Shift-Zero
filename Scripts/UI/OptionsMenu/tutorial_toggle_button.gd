extends Control

@onready var check_button: CheckButton = $HBoxContainer/CheckButton
@onready var state_label: Label = $HBoxContainer/StateLabel

var current_focus: String = ""

func _ready() -> void:
	check_button.toggled.connect(on_tutorial_toggled)
	load_data()

func load_data() -> void:
	on_tutorial_toggled(SettingsContainer.get_tutorial_set())

func set_label_text(pressed: bool) -> void:
	if !pressed:
		state_label.text = "OFF"
	else:
		state_label.text = "ON"


func on_tutorial_toggled(pressed: bool) -> void:
	set_label_text(pressed)
	check_button.button_pressed = pressed
	SettingsSignalBus.emit_on_tutorial_toggled(pressed)


func _on_focus_entered() -> void:
	if GameData.options_focus == "Gameplay":
		check_button.grab_focus()
	else:
		GameData.options_focus = "Gameplay"
		$"../../../..".grab_focus()



func _on_check_button_focus_entered() -> void:
	GameData.options_focus = "TutorialButton"
