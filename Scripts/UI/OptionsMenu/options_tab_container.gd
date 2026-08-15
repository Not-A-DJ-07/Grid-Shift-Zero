extends TabContainer

@onready var tab_sfx: SFXControl = $"../../TabSFX"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tab_selected.connect(on_tab_selected)

func on_tab_selected(_tab: int) -> void:
	tab_sfx.play()
