extends RichTextLabel

@onready var indicate_goal_sfx: SFXControl = $IndicateGoalSFX

var main: Node2D
var trigger_icon = preload("res://Assets/Icons/Trigger Tile Icon.png")
var goal_icon = preload("res://Assets/Icons/Goal Tile Icon.png")
var trigger_color = Color("00469d")
var goal_color = Color("137318")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	main = get_parent().get_parent()


func set_trigger_count():
	reset_text()
	add_image(trigger_icon, 24, 24)
	
	append_text(" Triggers: ")
	append_text("%s/%s" % [main.trig_num, main.trig_total])


func on_goal_enable():
	await set_text_tween(1.0, 1.0, 0.25)
	await set_text_tween(1.0, 0.0, 0.5)
	indicate_goal_sfx.play()
	reset_text()
	add_theme_color_override("font_shadow_color", goal_color)
	
	add_image(goal_icon, 24, 24)
	append_text(" Get to the Goal!")
	await set_text_tween(0.0, 1.0, 0.5)


func set_text_tween(start_value: float, end_value, display_seconds: float) -> void:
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

func reset_text():
	text = ""
	add_theme_color_override("font_shadow_color", trigger_color)
