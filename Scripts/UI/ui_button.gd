extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	resized.connect(set_pivot)
	
	await get_tree().process_frame
	set_pivot()

func set_pivot() -> void:
	custom_minimum_size = size
	#custom_maximum_size = size # Can be useful if menu stlye changes to left aligned
	print(name, " | ", custom_minimum_size)
	print(name, " Size | ", size)
	pivot_offset = size / 2

func _tween_scale(new_size: Vector2) -> void:
	create_tween().tween_property(self, "scale", new_size, 0.1)


func _on_mouse_entered():
	if Input.mouse_mode != Input.MOUSE_MODE_HIDDEN:
		grab_focus()
	if !disabled:
		_tween_scale(Vector2(1.1, 1.1))

func _on_mouse_exited():
	if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		grab_focus()
	if !disabled:
		_tween_scale(Vector2(1.0, 1.0))

func _on_focus_entered():
	if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		_tween_scale(Vector2(1.1, 1.1))

func _on_focus_exited():
	if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		_tween_scale(Vector2(1.0, 1.0))
