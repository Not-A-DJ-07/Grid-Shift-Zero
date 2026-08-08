extends Control

@onready var option_button: OptionButton = $HBoxContainer/OptionButton

# THIS IS FLAWED. FIND A DIFFERENT SYSTEM

const RESOLUTION_DICTIONARY: Dictionary = {
	"640 x 360" : Vector2i(640, 360),
	"1280 x 720" : Vector2i(1280, 720),
	"1920 x 1080" : Vector2i(1920, 1080),
	"2560 x 1440" : Vector2i(2560, 1440),
	"3840 x 2160" : Vector2i(3840, 2160)
}


func _ready() -> void:
	option_button.item_selected.connect(on_resolution_selected)
	SettingsSignalBus.on_window_mode_selected.connect(on_window_mode_selected)
	add_resolution_items()
	on_window_mode_selected(SettingsContainer.get_window_mode_index())
	load_data()

func load_data() -> void:
	on_resolution_selected(SettingsContainer.get_resolution_index())
	option_button.select(SettingsContainer.get_resolution_index())



func add_resolution_items() -> void:
	for resolution_size_text in RESOLUTION_DICTIONARY:
		option_button.add_item(resolution_size_text)
	

func on_resolution_selected(index: int) -> void:
	SettingsSignalBus.emit_on_resolution_selected(index)
	if SettingsContainer.window_mode_index in [1, 2]: # Remove if needed
		DisplayServer.window_set_size(RESOLUTION_DICTIONARY.values()[index])

func on_window_mode_selected(_index: int) -> void:
	match SettingsContainer.window_mode_index:
		0, 3: 
			option_button.disabled = true
			var current_screen = DisplayServer.window_get_current_screen()
			var screen_size = DisplayServer.screen_get_size(current_screen)
			
			for i in RESOLUTION_DICTIONARY.size():
				if screen_size == RESOLUTION_DICTIONARY.values()[i]:
					option_button.select(i)
					SettingsSignalBus.emit_on_resolution_selected(i)
					break
		1, 2:
			option_button.disabled = false
			option_button.select(DefaultSettingsResource.DEFAULT_RESOLUTION_INDEX)
			on_resolution_selected(DefaultSettingsResource.DEFAULT_RESOLUTION_INDEX)
			
			
