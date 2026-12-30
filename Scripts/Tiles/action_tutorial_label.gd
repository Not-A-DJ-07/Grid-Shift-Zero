@tool
extends Label


enum Mode {KEY, TILE}
@export var text_mode: Mode:
	set(value):
		text_mode = value
		notify_property_list_changed()

enum ActionInputs {INTERACT, ABILITY}
@export var action_options: ActionInputs
var action_name: String

enum Tiles {DASH, DESTROY, TRIGGER, GOAL, TELEPORTER}
@export var tile_type: Tiles
var tile_name: String



func _validate_property(property: Dictionary) -> void:
	if property.name == "action_options" and text_mode != Mode.KEY:
		property.usage &= ~PROPERTY_USAGE_EDITOR
	if property.name == "tile_type" and text_mode != Mode.TILE:
		property.usage &= ~PROPERTY_USAGE_EDITOR

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	if text_mode == Mode.KEY and not Engine.is_editor_hint(): # Tool mode check
		action_match()
		var key = SettingsContainer.get_keybind(action_name).as_text()
		if " - Physical" in key:
			key = key.replace(" - Physical", "")
		text = "Press " + key
	elif text_mode == Mode.TILE:
		tile_match()
		text = tile_name + " Tile"
	
	SettingsSignalBus.on_tutorial_toggled.connect(settings_toggle)

# 
func settings_toggle(state: bool) -> void:
	if !state:
		set_tween(1, 0, 0.25)
	else:
		set_tween(0, 1, 0.25)


func action_match():
	match action_options:
		ActionInputs.INTERACT:
			action_name = "interact"
			
		ActionInputs.ABILITY:
			action_name = "ability"


func tile_match():
	match tile_type:
		Tiles.DASH:
			tile_name = "Dash"
		Tiles.DESTROY:
			tile_name = "Destroy"
		Tiles.TRIGGER:
			tile_name = "Trigger"
		Tiles.GOAL:
			tile_name = "Goal"
		Tiles.TELEPORTER:
			tile_name = "Teleporter"
		


func set_tween(start_value: float, end_value, display_seconds: float) -> void:
	visible_ratio = start_value
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.tween_property(
		self,
		"visible_ratio",
		end_value,
		display_seconds
	)
	await tween.finished
	
