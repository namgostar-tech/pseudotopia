extends Control

@onready var desktop_os: Control = $".."

@export var username : String
@export var password : String

@onready var username_box: LineEdit = $LoginBox/Username
@onready var password_box: LineEdit = $LoginBox/Password
@onready var log_in_button: Button = $LoginBox/LogInButton

signal logged_in

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_log_in_button_pressed() -> void:
	if username_box.text == username and password_box.text == password:
		log_in_button.text = "Success"
		logged_in.emit()
		close_out()
	else:
		log_in_button.text = "Invalid Credentials"
		username_box.text = ""
		password_box.text = ""
		await get_tree().create_timer(2).timeout
		log_in_button.text = "Log In"

func close_out():
	await get_tree().create_timer(1).timeout
	hide()
	log_in_button.text = "Log In"
	username_box.text = ""
	password_box.text = ""
