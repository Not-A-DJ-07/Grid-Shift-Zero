extends Node

@onready var DEFAULT_SETTINGS: DefaultSettingsResource = preload("res://Scenes/Resources/Settings/DefaultSettings.tres")
@onready var keybind_resource: PlayerKeybindResource = preload("res://Scenes/Resources/Settings/PlayerKeybindDefault.tres")

var window_mode_index: int = 0
var resolution_index: int  = 0
var master_volume: float = 0.0
var music_volume: float = 0.0
var sfx_volume: float = 0.0
var tutorial_set: bool = true

var loaded_data: Dictionary = {}

func _ready() -> void:
	keybind_resource.initialize_keybinds()
	handle_signals()
	create_storage_dictionary()

func create_storage_dictionary() -> Dictionary:
	var settings_containter_dict: Dictionary = {
		"window_mode_index" : window_mode_index,
		"resolution_index" : resolution_index,
		"master_volume" : master_volume,
		"music_volume" : music_volume,
		"sfx_volume" : sfx_volume,
		"tutorial_set" : tutorial_set,
		"keybinds" : create_keybinds_dictionary()
	}
	
	return settings_containter_dict

func create_keybinds_dictionary() -> Dictionary:
	#print("Move Up keycode: ", keybind_resource.move_up_key.keycode)
	#print("Move Up physical keycode: ", keybind_resource.move_up_key.physical_keycode)
	var keybinds_container_dict: Dictionary = {
		keybind_resource.MOVE_UP : keybind_resource.move_up_key.physical_keycode,
		keybind_resource.MOVE_UP_AUX : keybind_resource.move_up_aux_key.physical_keycode,
		keybind_resource.MOVE_DOWN : keybind_resource.move_down_key.physical_keycode,
		keybind_resource.MOVE_DOWN_AUX : keybind_resource.move_down_aux_key.physical_keycode,
		keybind_resource.MOVE_LEFT : keybind_resource.move_left_key.physical_keycode,
		keybind_resource.MOVE_LEFT_AUX : keybind_resource.move_left_aux_key.physical_keycode,
		keybind_resource.MOVE_RIGHT : keybind_resource.move_right_key.physical_keycode,
		keybind_resource.MOVE_RIGHT_AUX : keybind_resource.move_right_aux_key.physical_keycode,
		keybind_resource.INTERACT : keybind_resource.interact_key.physical_keycode,
		keybind_resource.INTERACT_AUX : keybind_resource.interact_aux_key.physical_keycode,
		keybind_resource.ABILITY : keybind_resource.ability_key.physical_keycode,
		keybind_resource.ABILITY_AUX : keybind_resource.ability_aux_key.physical_keycode,
		keybind_resource.DISCARD_ABILITY: keybind_resource.discard_ability_key.physical_keycode,
		keybind_resource.DISCARD_ABILITY_AUX : keybind_resource.discard_ability_aux_key.physical_keycode
	}
	return keybinds_container_dict




func get_window_mode_index() -> int:
	if loaded_data == {}:
		return DEFAULT_SETTINGS.DEFAULT_WINDOW_MODE_INDEX
	return window_mode_index

func get_resolution_index() -> int:
	if loaded_data == {}:
		return DEFAULT_SETTINGS.DEFAULT_RESOLUTION_INDEX
	return resolution_index

func get_master_volume() -> float:
	if loaded_data == {}:
		return DEFAULT_SETTINGS.DEFAULT_MASTER_VOLUME
	return master_volume

func get_music_volume() -> float:
	if loaded_data == {}:
		return DEFAULT_SETTINGS.DEFAULT_MUSIC_VOLUME
	return music_volume

func get_sfx_volume() -> float:
	if loaded_data == {}:
		return DEFAULT_SETTINGS.DEFAULT_SFX_VOLUME
	return sfx_volume

func get_tutorial_set() -> bool:
	if loaded_data == {}:
		return DEFAULT_SETTINGS.DEFAULT_TUTORIAL_SET
	return tutorial_set

func get_keybind(action: String):
	if !loaded_data.has("keybinds"):
		match action:
			keybind_resource.MOVE_UP:
				return keybind_resource.DEFAULT_MOVE_UP_KEY
			keybind_resource.MOVE_UP_AUX:
				return keybind_resource.DEFAULT_MOVE_UP_AUX_KEY
			keybind_resource.MOVE_DOWN:
				return keybind_resource.DEFAULT_MOVE_DOWN_KEY
			keybind_resource.MOVE_DOWN_AUX:
				return keybind_resource.DEFAULT_MOVE_DOWN_AUX_KEY
			keybind_resource.MOVE_LEFT:
				return keybind_resource.DEFAULT_MOVE_LEFT_KEY
			keybind_resource.MOVE_LEFT_AUX:
				return keybind_resource.DEFAULT_MOVE_LEFT_AUX_KEY
			keybind_resource.MOVE_RIGHT:
				return keybind_resource.DEFAULT_MOVE_RIGHT_KEY
			keybind_resource.MOVE_RIGHT_AUX:
				return keybind_resource.DEFAULT_MOVE_RIGHT_AUX_KEY
			keybind_resource.INTERACT:
				return keybind_resource.DEFAULT_INTERACT_KEY
			keybind_resource.INTERACT_AUX:
				return keybind_resource.DEFAULT_INTERACT_AUX_KEY
			keybind_resource.ABILITY:
				return keybind_resource.DEFAULT_ABILITY_KEY
			keybind_resource.ABILITY_AUX:
				return keybind_resource.DEFAULT_ABILITY_AUX_KEY
			keybind_resource.DISCARD_ABILITY:
				return keybind_resource.DEFAULT_DISCARD_ABILITY_KEY
			keybind_resource.DISCARD_ABILITY_AUX:
				return keybind_resource.DEFAULT_DISCARD_ABILITY_AUX_KEY
	else:
		match action:
			keybind_resource.MOVE_UP:
				return keybind_resource.move_up_key
			keybind_resource.MOVE_UP_AUX:
				return keybind_resource.move_up_aux_key
			keybind_resource.MOVE_DOWN:
				return keybind_resource.move_down_key
			keybind_resource.MOVE_DOWN_AUX:
				return keybind_resource.move_down_aux_key
			keybind_resource.MOVE_LEFT:
				return keybind_resource.move_left_key
			keybind_resource.MOVE_LEFT_AUX:
				return keybind_resource.move_left_aux_key
			keybind_resource.MOVE_RIGHT:
				return keybind_resource.move_right_key
			keybind_resource.MOVE_RIGHT_AUX:
				return keybind_resource.move_right_aux_key
			keybind_resource.INTERACT:
				return keybind_resource.interact_key
			keybind_resource.INTERACT_AUX:
				return keybind_resource.interact_aux_key
			keybind_resource.ABILITY:
				return keybind_resource.ability_key
			keybind_resource.ABILITY_AUX:
				return keybind_resource.ability_aux_key
			keybind_resource.DISCARD_ABILITY:
				return keybind_resource.discard_ability_key
			keybind_resource.DISCARD_ABILITY_AUX:
				return keybind_resource.discard_ability_aux_key



func on_window_mode_selected(index: int) -> void:
	window_mode_index = index

func on_resolution_selected(index: int) -> void:
	resolution_index = index

func on_master_sound_set(value: float) -> void:
	master_volume = value

func on_music_sound_set(value: float) -> void:
	music_volume = value

func on_sfx_sound_set(value: float) -> void:
	sfx_volume = value

func on_tutorial_toggled(toggled: bool) -> void:
	tutorial_set = toggled

func set_keybind(action: String, event) -> void:
	match action:
		keybind_resource.MOVE_UP:
			keybind_resource.move_up_key = event
		keybind_resource.MOVE_UP_AUX:
			keybind_resource.move_up_aux_key = event
		keybind_resource.MOVE_DOWN:
			keybind_resource.move_down_key = event
		keybind_resource.MOVE_DOWN_AUX:
			keybind_resource.move_down_aux_key = event
		keybind_resource.MOVE_LEFT:
			keybind_resource.move_left_key = event
		keybind_resource.MOVE_LEFT_AUX:
			keybind_resource.move_left_aux_key = event
		keybind_resource.MOVE_RIGHT:
			keybind_resource.move_right_key = event
		keybind_resource.MOVE_RIGHT_AUX:
			keybind_resource.move_right_aux_key = event
		keybind_resource.INTERACT:
			keybind_resource.interact_key = event
		keybind_resource.INTERACT_AUX:
			keybind_resource.interact_aux_key = event
		keybind_resource.ABILITY:
			keybind_resource.ability_key = event
		keybind_resource.ABILITY_AUX:
			keybind_resource.ability_aux_key = event
		keybind_resource.DISCARD_ABILITY:
			keybind_resource.discard_ability_key = event
		keybind_resource.DISCARD_ABILITY_AUX:
			keybind_resource.discard_ability_aux_key = event



#func on_keybinds_loaded(data: Dictionary) -> void:
	#var loaded_move_up = InputEventKey.new()
	#var loaded_move_up_aux = InputEventKey.new()
	#var loaded_move_down = InputEventKey.new()
	#var loaded_move_down_aux = InputEventKey.new()
	#var loaded_move_left = InputEventKey.new()
	#var loaded_move_left_aux = InputEventKey.new()
	#var loaded_move_right = InputEventKey.new()
	#var loaded_move_right_aux = InputEventKey.new()
	#var loaded_interact = InputEventKey.new()
	#var loaded_interact_aux = InputEventKey.new()
	#var loaded_ability = InputEventKey.new()
	#var loaded_ability_aux = InputEventKey.new()
	#var loaded_discard_ability = InputEventKey.new()
	#var loaded_discard_ability_aux = InputEventKey.new()
	#
	## Note: data.____ may need to be capitalized
	#loaded_move_up.set_physical_keycode(int(data.move_up))
	#loaded_move_up_aux.set_physical_keycode(int(data.move_up_aux))
	#loaded_move_down.set_physical_keycode(int(data.move_down))
	#loaded_move_down_aux.set_physical_keycode(int(data.move_down_aux))
	#loaded_move_left.set_physical_keycode(int(data.move_left))
	#loaded_move_left_aux.set_physical_keycode(int(data.move_left_aux))
	#loaded_move_right.set_physical_keycode(int(data.move_right))
	#loaded_move_right_aux.set_physical_keycode(int(data.move_right_aux))
	#loaded_interact.set_physical_keycode(int(data.interact))
	#loaded_interact_aux.set_physical_keycode(int(data.interact_aux))
	#loaded_ability.set_physical_keycode(int(data.ability))
	#loaded_ability_aux.set_physical_keycode(int(data.ability_aux))
	#loaded_discard_ability.set_physical_keycode(int(data.discard_ability))
	#loaded_discard_ability_aux.set_physical_keycode(int(data.discard_ability_aux))
	#
	#keybind_resource.move_up_key = loaded_move_up
	#keybind_resource.move_up_aux_key = loaded_move_up_aux
	#keybind_resource.move_down_key = loaded_move_down
	#keybind_resource.move_down_aux_key = loaded_move_down_aux
	#keybind_resource.move_left_key = loaded_move_left
	#keybind_resource.move_left_aux_key = loaded_move_left_aux
	#keybind_resource.move_right_key = loaded_move_right
	#keybind_resource.move_right_aux_key = loaded_move_right_aux
	#keybind_resource.interact_key = loaded_interact
	#keybind_resource.interact_aux_key = loaded_interact_aux
	#keybind_resource.ability_key = loaded_ability
	#keybind_resource.ability_aux_key = loaded_ability_aux
	#keybind_resource.discard_ability_key = loaded_discard_ability
	#keybind_resource.discard_ability_aux_key = loaded_discard_ability_aux
#	


func on_keybinds_loaded(data: Dictionary) -> void:
	var loaded_move_up = InputEventKey.new()
	var loaded_move_up_aux = InputEventKey.new()
	var loaded_move_down = InputEventKey.new()
	var loaded_move_down_aux = InputEventKey.new()
	var loaded_move_left = InputEventKey.new()
	var loaded_move_left_aux = InputEventKey.new()
	var loaded_move_right = InputEventKey.new()
	var loaded_move_right_aux = InputEventKey.new()
	var loaded_interact = InputEventKey.new()
	var loaded_interact_aux = InputEventKey.new()
	var loaded_ability = InputEventKey.new()
	var loaded_ability_aux = InputEventKey.new()
	var loaded_discard_ability = InputEventKey.new()
	var loaded_discard_ability_aux = InputEventKey.new()

	loaded_move_up.set_physical_keycode(int(data.get(keybind_resource.MOVE_UP, keybind_resource.DEFAULT_MOVE_UP_KEY.physical_keycode)))
	loaded_move_up_aux.set_physical_keycode(int(data.get(keybind_resource.MOVE_UP_AUX, keybind_resource.DEFAULT_MOVE_UP_AUX_KEY.physical_keycode)))
	loaded_move_down.set_physical_keycode(int(data.get(keybind_resource.MOVE_DOWN, keybind_resource.DEFAULT_MOVE_DOWN_KEY.physical_keycode)))
	loaded_move_down_aux.set_physical_keycode(int(data.get(keybind_resource.MOVE_DOWN_AUX, keybind_resource.DEFAULT_MOVE_DOWN_AUX_KEY.physical_keycode)))
	loaded_move_left.set_physical_keycode(int(data.get(keybind_resource.MOVE_LEFT, keybind_resource.DEFAULT_MOVE_LEFT_KEY.physical_keycode)))
	loaded_move_left_aux.set_physical_keycode(int(data.get(keybind_resource.MOVE_LEFT_AUX, keybind_resource.DEFAULT_MOVE_LEFT_AUX_KEY.physical_keycode)))
	loaded_move_right.set_physical_keycode(int(data.get(keybind_resource.MOVE_RIGHT, keybind_resource.DEFAULT_MOVE_RIGHT_KEY.physical_keycode)))
	loaded_move_right_aux.set_physical_keycode(int(data.get(keybind_resource.MOVE_RIGHT_AUX, keybind_resource.DEFAULT_MOVE_RIGHT_AUX_KEY.physical_keycode)))
	loaded_interact.set_physical_keycode(int(data.get(keybind_resource.INTERACT, keybind_resource.DEFAULT_INTERACT_KEY.physical_keycode)))
	loaded_interact_aux.set_physical_keycode(int(data.get(keybind_resource.INTERACT_AUX, keybind_resource.DEFAULT_INTERACT_AUX_KEY.physical_keycode)))
	loaded_ability.set_physical_keycode(int(data.get(keybind_resource.ABILITY, keybind_resource.DEFAULT_ABILITY_KEY.physical_keycode)))
	loaded_ability_aux.set_physical_keycode(int(data.get(keybind_resource.ABILITY_AUX, keybind_resource.DEFAULT_ABILITY_AUX_KEY.physical_keycode)))
	loaded_discard_ability.set_physical_keycode(int(data.get(keybind_resource.DISCARD_ABILITY, keybind_resource.DEFAULT_DISCARD_ABILITY_KEY.physical_keycode)))
	loaded_discard_ability_aux.set_physical_keycode(int(data.get(keybind_resource.DISCARD_ABILITY_AUX, keybind_resource.DEFAULT_DISCARD_ABILITY_AUX_KEY.physical_keycode)))

	keybind_resource.move_up_key = loaded_move_up
	keybind_resource.move_up_aux_key = loaded_move_up_aux
	keybind_resource.move_down_key = loaded_move_down
	keybind_resource.move_down_aux_key = loaded_move_down_aux
	keybind_resource.move_left_key = loaded_move_left
	keybind_resource.move_left_aux_key = loaded_move_left_aux
	keybind_resource.move_right_key = loaded_move_right
	keybind_resource.move_right_aux_key = loaded_move_right_aux
	keybind_resource.interact_key = loaded_interact
	keybind_resource.interact_aux_key = loaded_interact_aux
	keybind_resource.ability_key = loaded_ability
	keybind_resource.ability_aux_key = loaded_ability_aux
	keybind_resource.discard_ability_key = loaded_discard_ability
	keybind_resource.discard_ability_aux_key = loaded_discard_ability_aux


func on_settings_data_loaded(data: Dictionary) -> void:
	loaded_data = data
	
	if loaded_data.is_empty():
		return
	
	on_window_mode_selected(loaded_data.window_mode_index)
	on_resolution_selected(loaded_data.resolution_index)
	on_master_sound_set(loaded_data.master_volume)
	on_music_sound_set(loaded_data.music_volume)
	on_sfx_sound_set(loaded_data.sfx_volume)
	on_tutorial_toggled(loaded_data.tutorial_set)
	on_keybinds_loaded(loaded_data.get("keybinds", {}))


func handle_signals() -> void:
	SettingsSignalBus.on_window_mode_selected.connect(on_window_mode_selected)
	SettingsSignalBus.on_resolution_selected.connect(on_resolution_selected)
	SettingsSignalBus.on_master_sound_set.connect(on_master_sound_set)
	SettingsSignalBus.on_music_sound_set.connect(on_music_sound_set)
	SettingsSignalBus.on_sfx_sound_set.connect(on_sfx_sound_set)
	SettingsSignalBus.on_tutorial_toggled.connect(on_tutorial_toggled)
	SettingsSignalBus.load_settings_data.connect(on_settings_data_loaded)
	
	
