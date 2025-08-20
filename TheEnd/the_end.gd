extends Control

@onready var scroll: Panel = $Scroll
@onready var panel_2: Panel = $Panel2
@onready var panel: Panel = $Panel
@onready var cover: ColorRect = $Cover

func _ready():
	await get_tree().create_timer(3).timeout
	cover.hide()
	scroll.position.y = panel_2.position.y

func _physics_process(delta: float) -> void:
	scroll.position.y -= delta * 30
