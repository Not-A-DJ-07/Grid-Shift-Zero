class_name SettingsTabContainer
extends Panel

@onready var options_menu: Control = $".."
@onready var tab_container: TabContainer = $TabContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	options_menu.visibility_changed.connect(_on_options_menu_visibility_changed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	options_menu_inputs()
	

func change_tab(tab: int) -> void:
	tab_container.set_current_tab(tab)


func options_menu_inputs() -> void:
	if Input.is_action_just_pressed("ui_focus_next") and options_menu.visible:
		if tab_container.current_tab >= tab_container.get_tab_count() -1:
			change_tab(0)
			tab_container.get_tab_control(0).grab_focus()
			GameData.options_focus = tab_container.get_tab_control(0).name
			print(GameData.options_focus)
			return
		
		var next_tab = tab_container.current_tab + 1
		change_tab(next_tab)
		tab_container.get_tab_control(next_tab).grab_focus()
		GameData.options_focus = tab_container.get_tab_control(next_tab).name
		print(GameData.options_focus)
		
		
	if Input.is_action_just_pressed("ui_focus_prev") and options_menu.visible:
		if tab_container.current_tab == 0:
			change_tab(tab_container.get_tab_count() - 1)
			tab_container.get_tab_control(tab_container.get_tab_count() - 1).grab_focus()
			GameData.options_focus = tab_container.get_tab_control(tab_container.get_tab_count() - 1).name
			print(GameData.options_focus)
			return
		
		var previous_tab = tab_container.current_tab - 1
		change_tab(previous_tab)
		tab_container.get_tab_control(previous_tab).grab_focus()
		GameData.options_focus = tab_container.get_tab_control(previous_tab).name
		print(GameData.options_focus)


func _on_options_menu_visibility_changed() -> void:
	if options_menu.visible:
		tab_container.get_tab_control(tab_container.current_tab).grab_focus()
		GameData.options_focus = tab_container.get_tab_control(tab_container.current_tab).name
		#print(GameData.options_focus)
