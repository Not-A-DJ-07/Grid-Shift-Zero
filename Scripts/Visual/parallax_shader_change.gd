extends Node2D

@export var new_palette: CompressedTexture2D

func _ready() -> void:
	EventBus.on_goal_activated.connect(change_color_palette)

func change_color_palette() -> void:
	var mat = material as ShaderMaterial
	if mat and new_palette:
		var tween = create_tween()
		#tween.tween_property(self.material, "shader_parameter/new_palette", new_palette, 0.0)
		tween.tween_property(self, "self_modulate", Color(1.0, 1.0, 1.0, 0.0), 0.25)
		mat.set_shader_parameter("new_palette", new_palette)
		tween.tween_property(self, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.25)
		
