extends CanvasLayer

@onready var options_menu: CanvasLayer = $"../OptionsMenu"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visibility_changed.connect(on_visibility_changed)
	visible = false
	#get_tree().paused = false


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel") and GameData.can_pause:
		if get_tree().paused:
			visible = false
			get_tree().paused = false
		else:
			visible = true
			get_tree().paused = true

func _on_resume_button_pressed() -> void:
	visible = false
	get_tree().paused = false

func _on_retry_button_pressed() -> void:
	var temp = get_parent()
	visible = false
	get_tree().paused = false
	
	await temp._load_level(temp.level, false)
	
	#get_tree().reload_current_scene()


func _on_options_button_pressed() -> void:
	GameData.menu_name = "PauseMenu"
	visible = false
	options_menu.visible = true
	GameData.can_pause = false
	


func _on_main_menu_button_pressed() -> void:
	
	var main = get_parent()
	
	var start = main.get_node_or_null("Menus")
	start = start.get_node_or_null("MainMenu")
	var level = main.get_node_or_null("LevelRoot")
	var hud = main.get_node("HUD").get_node("Ability HUD")
	hud.visible = false
	if start and level:
		visible = false
		get_tree().paused = false
		level.queue_free()
		
		# Change in the future
		main.level = 0
		
		start.visible = true
	GameData.can_pause = false


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func on_visibility_changed() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
