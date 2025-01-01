extends GameScene

@onready var buildings: Node3D = $Buildings

func _process(delta: float) -> void:
	#super._process(delta)
	buildings.global_position = player.global_position
