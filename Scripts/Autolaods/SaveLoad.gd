extends Node

const SAVE_PATH: String = "user://GameSave.save"

var save_data: Dictionary = {
	"current_level": "",
	"current_checkpoint": "",
	"collected_modules": []
	
}

func _ready() -> void:
	load_game()

func save_game() -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	#file.store_var(save_data)
	#file.close()
	var json_data_string = JSON.stringify(save_data)
	
	file.store_line(json_data_string)
	#print("Saved!")
	#print(save_data)
	EventBus.emit_on_game_saved()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var save_data_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var loaded_data : Dictionary = {}
	
	while save_data_file.get_position() < save_data_file.get_length():
		var json_string = save_data_file.get_line()
		var json = JSON.new()
		var _parsed_result = json.parse(json_string)
		
		loaded_data = json.get_data()
		#print("From load_game() in SaveLoad.gd")
		#print(loaded_data)
	
	save_data = loaded_data
	#SettingsSignalBus.emit_load_settings_data(loaded_data)
	# If errors appear, consider removing the code below
	#loaded_data = {}
