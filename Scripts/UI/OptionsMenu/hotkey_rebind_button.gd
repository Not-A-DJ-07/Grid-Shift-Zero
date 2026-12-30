class_name HotkeyRebindButton
extends Control
@onready var label: Label = $HBoxContainer/Label
@onready var button_1: Button = $HBoxContainer/Button1
@onready var button_2: Button = $HBoxContainer/Button2

@export var action_name: String = ""


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process_unhandled_key_input(false)
	_set_action_name()
	load_keybinds()


#func load_keybinds() -> void:
#	var aux_action_name = action_name + "_aux"
#	
#	var keybind = SettingsContainer.get_keybind(action_name)
#	var aux_keybind = SettingsContainer.get_keybind(aux_action_name)
#	
#	_rebind_action_key(SettingsContainer.get_keybind(action_name), 0)
#	_rebind_action_key(SettingsContainer.get_keybind(aux_action_name), 1)
#	
#	if SettingsContainer.loaded_data == {}:
#		_set_text_for_event(keybind, 0)
#		_set_text_for_event(aux_keybind, 1)
	

func load_keybinds() -> void:
	var aux_action_name = action_name + "_aux"

	var keybind = SettingsContainer.get_keybind(action_name)
	var aux_keybind = SettingsContainer.get_keybind(aux_action_name)

	# Rebuild the InputMap action using both keybinds.
	#InputMap.action_erase_events(action_name)
	#InputMap.action_add_event(action_name, keybind)
	#InputMap.action_add_event(action_name, aux_keybind)

	_set_text_for_event(keybind, 0)
	_set_text_for_event(aux_keybind, 1)


func _set_action_name() -> void:
	label.text = "Unassigned"
	
	match action_name:
		"move_left":
			label.text = "Move Left"
		"move_right":
			label.text = "Move Right"
		"move_up":
			label.text = "Move Up"
		"move_down":
			label.text = "Move Down"
		"interact":
			label.text = "Interact"
		"ability":
			label.text = "Activate Ability"
		"discard_ability":
			label.text = "Discard Ability"


func _set_text_for_key(button: int):
	var action_events = InputMap.action_get_events(action_name)
	#print(action_events)
	var action_event = action_events[button]
	
	var action_keycode
	if action_event is InputEventKey:
		action_keycode = OS.get_keycode_string(action_event.physical_keycode)
	
	if action_keycode == null:
		action_keycode = "test"
	
	if button == 0:
		button_1.text = "%s" % action_keycode
	elif button == 1:
		button_2.text = "%s" % action_keycode


#func _set_text_for_event(event: InputEvent, button: int):
#	var action_keycode = ""
#	#if event is InputEventKey:
#	action_keycode = OS.get_keycode_string(event.keycode)
#	
#	if action_keycode == null:
#		action_keycode = "test"
#	
#	if button == 0:
#		button_1.text = "%s" % action_keycode
#	elif button == 1:
#		button_2.text = "%s" % action_keycode


func _set_text_for_event(event: InputEvent, button: int):
	var action_keycode = ""

	if event is InputEventKey:
		#if event.physical_keycode != 0:
		action_keycode = OS.get_keycode_string(event.physical_keycode)
		#else:
		#	action_keycode = OS.get_keycode_string(event.keycode)

	if action_keycode == "":
		action_keycode = "Unassigned"

	if button == 0:
		button_1.text = action_keycode
	elif button == 1:
		button_2.text = action_keycode


func _on_button_1_toggled(toggled_on: bool) -> void:
	if toggled_on:
		button_1.text = "Press Any Key..."
		set_process_unhandled_key_input(toggled_on)
		
		for i in get_tree().get_nodes_in_group("hotkey_button"):
			if i.action_name != self.action_name:
				i.button_1.toggle_mode = false
				i.set_process_unhandled_key_input(false)
	else:
		for i in get_tree().get_nodes_in_group("hotkey_button"):
			if i.action_name != self.action_name:
				i.button_1.toggle_mode = true
				i.set_process_unhandled_key_input(false)
		
		#_set_text_for_key(0)


func _on_button_2_toggled(toggled_on: bool) -> void:
	if toggled_on:
		button_2.text = "Press Any Key..."
		set_process_unhandled_key_input(toggled_on)
		
		for i in get_tree().get_nodes_in_group("hotkey_button"):
			if i.action_name != self.action_name:
				i.button_2.toggle_mode = false
				i.set_process_unhandled_key_input(false)
	else:
		for i in get_tree().get_nodes_in_group("hotkey_button"):
			if i.action_name != self.action_name:
				i.button_2.toggle_mode = true
				i.set_process_unhandled_key_input(false)
		
		#_set_text_for_key(1)


func _unhandled_key_input(event: InputEvent) -> void:
	if button_1.button_pressed:
		_rebind_action_key(event, 0)
		button_1.button_pressed = false
	elif button_2.button_pressed:
		_rebind_action_key(event, 1)
		button_2.button_pressed = false


func _rebind_action_key(event: InputEvent, button: int) -> void:
	var temp_name = null
	
	var action_events: Array[InputEvent] = InputMap.action_get_events(action_name)
	action_events.remove_at(button)
	action_events.insert(button, event)
	
	InputMap.action_erase_events(action_name)
	for action in action_events:
		#print(action)
		InputMap.action_add_event(action_name, action)
	
	if button == 1:
		temp_name = action_name
		action_name += "_aux"
	
	SettingsContainer.set_keybind(action_name, event)
	
	set_process_unhandled_key_input(false)
	if button == 1:
		action_name = temp_name
	
	_set_text_for_key(button)
