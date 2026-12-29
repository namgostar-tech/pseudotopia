extends Interactable

@export var floppy_disk_item : Item
@onready var floppy_disk: MeshInstance3D = $FloppyDisk

func interact() -> void:
	super.interact()
	if PLAYER.HAND.get_child_count() > 0 \
	and PLAYER.HAND.get_child(0) is Drop \
	and PLAYER.HAND.get_child(0).item == floppy_disk_item:
		PLAYER.HAND.get_child(0).queue_free()
		floppy_disk.show()
		var data_center := Global.level as DataCenter
		if data_center:
			data_center.end_game()
