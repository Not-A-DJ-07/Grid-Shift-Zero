extends RichTextLabel

var main: Node2D

var module_icon = preload("res://Assets/Icons/Module Icon.png")
var empty_icon = preload("res://Assets/Collectables/Module Empty.png")

func _ready() -> void:
	#main = get_parent().get_parent()
	main = get_node("/root/Main")
	EventBus.on_module_collected.connect(collected_module)


func collected_module():
	reset_text()
	for i in main.module_total:
		if i < main.module_count:
			add_image(module_icon)
		else:
			add_image(empty_icon)


func reset_text():
	text = ""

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
