class_name Charger
extends Interactable

@onready var phone_position = $PhonePosition
@onready var spotlight = $Spotlight

var phone
var player_xz

func _process(delta):
	if phone_position.get_child_count() > 0:
		spotlight.light_energy = 0.4 * phone_position.get_child(0).os.brightness
		spotlight.show()
	else:
		spotlight.hide()
	can_interact = phone_position.get_child_count() > 0 and Global.player.HAND.get_child_count() == 0 \
	or Global.player.HAND.get_child_count() > 0 and Global.player.HAND.get_child(0) is Phone

func interact():
	super.interact()
	if phone_position.get_child_count() > 0 and Global.player.HAND.get_child_count() == 0:
		phone = phone_position.get_child(0)
		phone_position.remove_child(phone)
		into_hand(phone)
		Global.player.HAND.add_child(phone)
		phone.rotation = Vector3.ZERO
	else:
		if Global.player.HAND.get_child_count() > 0:
			phone = Global.player.HAND.get_child(0)
		if phone is Phone:
			Global.player.HAND.remove_child(phone)
			out_of_hand(phone)
			phone_position.add_child(phone)
			player_xz = Vector3(Global.player.global_position.x, phone.global_position.y, Global.player.global_position.z)
			phone.look_at_from_position(phone.global_position, player_xz, Vector3.UP)
			phone.rotation_degrees.x -= 90
			phone.rotation_degrees.y += 180
	phone = null

func out_of_hand(object: Phone):
	var new_material = object.mesh.material_override
	object.os.charging = true
	new_material.set_shader_parameter("in_hand", false)
	object.mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if object is Phone:
		var new_screen_material = object.screen_mesh.material_override
		new_screen_material.set_flag(0, false)
	object.freeze = true
	object.COLLISION_SHAPE_3D.disabled = true
	
func into_hand(object: Phone):
	var new_material = object.mesh.material_override
	object.os.charging = false
	new_material.set_shader_parameter("in_hand", true)
	object.mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if object is Phone:
		var new_screen_material = object.screen_mesh.material_override
		new_screen_material.set_flag(0, true)
	object.freeze = true
	object.COLLISION_SHAPE_3D.disabled = true
