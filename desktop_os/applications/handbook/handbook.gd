extends Application

@onready var menu: VBoxContainer = $Menu
@onready var texture_rect: TextureRect = $ScrollContainer/TextureRect
@onready var back: Button = $Back

@export var pages : Dictionary

func show_page(page : String) -> void:
	menu.hide()
	texture_rect.texture = pages[page]
	texture_rect.show()
	back.show()

func open_menu() -> void:
	menu.show()
	texture_rect.hide()
	back.hide()

func _on_clock_pressed() -> void:
	show_page("clock")

func _on_manager_pressed() -> void:
	show_page("manager")

func _on_security_pressed() -> void:
	show_page("security")

func _on_sloppr_pressed() -> void:
	show_page("sloppr")

func _on_news_pressed() -> void:
	show_page("news")

func _on_stocks_pressed() -> void:
	show_page("stocks")

func _on_mess_pressed() -> void:
	show_page("mess")

func _on_check_empl_pressed() -> void:
	show_page("check_empl")

func _on_toilet_pressed() -> void:
	show_page("toilet")

func _on_eco_config_pressed() -> void:
	show_page("eco_config")

func _on_back_pressed() -> void:
	open_menu()
