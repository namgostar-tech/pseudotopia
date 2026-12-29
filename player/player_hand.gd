class_name PlayerHand
extends RefCounted

## Handles player hand tweening, smoothing toward reference transforms, and dropping items.

static func tween_hand(player: Player, new_reference: Node3D, duration: float, hpi: Variant) -> void:
	if player.hand_pos_index != hpi and player.hand_new_pos_index != hpi:
		player.hand_new_pos_index = hpi
		var tween := player.get_tree().create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel(true)
		tween.tween_property(player.CAMERA, "rotation", Vector3.ZERO, duration)
		tween.tween_property(player.HAND, "transform", new_reference.transform, duration)
		await player.get_tree().create_timer(duration).timeout
		if player.eating:
			player.player_eat()
		else:
			if player.coffee_slurp.playing:
				player.coffee_slurp.stop()
				if player.HAND.get_child_count() == 0 and !player.INVENTORY_INTERFACE.visible:
					player.coffee_exhale.play()
			if player.munching.playing:
				player.munching.stop()
				if player.HAND.get_child_count() == 0 and !player.INVENTORY_INTERFACE.visible:
					player.coffee_exhale.play()
		if player.vaping:
			player.player_vape()
		player.hand_pos_index = hpi
	elif player.hand_pos_index == hpi and player.hand_new_pos_index == hpi:
		player.CAMERA.rotation = Vector3.ZERO
		player.HAND.transform = new_reference.transform


static func summon_drop(player: Player, new_item: Item) -> void:
	var drop = new_item.drop.instantiate()
	drop.item = new_item.duplicate()
	player.get_tree().root.add_child(drop)
	drop.rotation_degrees.x = randf_range(-10, 10)
	drop.rotation_degrees.y = randf_range(-10, 10)
	drop.rotation_degrees.z = randf_range(-10, 10)
	drop.global_position = (player.CAMERA_CONTROLLER.global_transform.basis * (Vector3.FORWARD * 0.75)) + player.CAMERA_CONTROLLER.global_position


static func move_hand(player: Player, new_reference: Node3D, time_mult: float, delta: float) -> void:
	player.CAMERA.rotation.z = lerpf(player.CAMERA.rotation.z, 0.0, delta * 5)
	player.CAMERA.rotation.x = lerpf(player.CAMERA.rotation.x, 0.0, delta * 5)
	player.HAND.global_position = lerp(player.HAND.global_position, new_reference.global_position, delta * 4 * time_mult)
	player.HAND.global_rotation.x = lerp_angle(player.HAND.global_rotation.x, new_reference.global_rotation.x, delta * time_mult)
	player.HAND.global_rotation.y = lerp_angle(player.HAND.global_rotation.y, new_reference.global_rotation.y, delta * time_mult)
	player.HAND.global_rotation.z = lerp_angle(player.HAND.global_rotation.z, new_reference.global_rotation.z, delta * time_mult)
