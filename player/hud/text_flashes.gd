class_name TextFlashes
extends Control

@onready var text_flash_instance: TextFlash = $TextFlash
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

@export var user_interface: Control
@export_multiline var phrases : String

var phrase_array
var text_flash: TextFlash

func _ready() -> void:
	phrase_array = Array(phrases.split("\n"))
	text_flash = text_flash_instance.duplicate()
	text_flash_instance.queue_free()

func _process(delta: float) -> void:
	if get_child_count() > 1:
		audio_stream_player.volume_db = -10.0
	else:
		audio_stream_player.volume_db = -80.0

func flash_text(in_phrase : Array = []) -> void:
	var this_phrase : String
	var word_array : Array
	if in_phrase.is_empty():
		this_phrase = phrase_array.pick_random()
	else:
		this_phrase = in_phrase.pick_random()
	word_array = Array(this_phrase.split(" "))
	var phrase_length = word_array.size()
	var i = 0
	for word in word_array:
		var new_text_flash = text_flash.duplicate()
		new_text_flash.user_interface = user_interface
		add_child(new_text_flash)
		new_text_flash.text = word
		new_text_flash.min_bound = 0
		new_text_flash.max_bound = user_interface.window_size.x
		new_text_flash.among = word_array.size()
		if word_array.size() > 1:
			if i != 0:
				new_text_flash.min_bound = (user_interface.window_size.x / word_array.size()) * (i)
			new_text_flash.max_bound = (user_interface.window_size.x / word_array.size()) * (i + 1)
		i += 1
