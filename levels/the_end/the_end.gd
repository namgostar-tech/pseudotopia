extends Control

@onready var scroll: Panel = $Scroll
@onready var panel_2: Panel = $Panel2
@onready var panel: Panel = $Panel
@onready var cover: ColorRect = $Cover
@onready var main_menu: Button = $MainMenu

func _ready() -> void:
	await get_tree().create_timer(3).timeout
	cover.hide()
	scroll.position.y = panel_2.position.y
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	scroll.position.y -= delta * 30
	if scroll.position.y < -3000:
		main_menu.show()

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file(LevelRegistry.MAIN_MENU)
