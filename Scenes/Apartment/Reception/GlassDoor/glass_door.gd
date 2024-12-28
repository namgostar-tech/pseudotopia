extends Door

@onready var glass_window: MeshInstance3D = $GlassWindow

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	glass_window.top_level = true
