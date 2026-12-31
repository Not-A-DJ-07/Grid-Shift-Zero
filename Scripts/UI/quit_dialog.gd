extends Control

@onready var yes: Button = $Yes
@onready var no: Button = $No


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause") or event.is_action_pressed("controller_cancel") and visible:
		_on_no_pressed()



func _on_yes_pressed() -> void:
	get_tree().quit()


func _on_no_pressed() -> void:
	#visible = false
	set_deferred("visible", false)
	#GameData.can_pause = true


func _on_visibility_changed() -> void:
	if visible:
		no.grab_focus()
	else:
		var parent = get_parent()
		if parent is Control:
			parent.grab_focus()
