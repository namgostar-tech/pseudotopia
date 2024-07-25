extends SubViewportContainer

@onready var hand = $SubViewport/Hand

func _process(delta):
	if hand.get_child_count() > 0:
		show()
	else:
		hide()
