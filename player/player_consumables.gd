class_name PlayerConsumables
extends RefCounted

## Handles player vape timer/clouds and food/beverage consumption animations.

static func start_vape_timeout(player: Player) -> void:
	player.VAPE_TIMEOUT.start()
	player.can_vape = false


static func end_vape_timeout(player: Player) -> void:
	player.can_vape = true


static func player_vape(player: Player) -> void:
	if player.HAND.get_child_count() > 0 and player.HAND.get_child(0) is GoopBar:
		player.VAPE_TIMER.start(player.HAND.get_child(0).item.custom_data["duration"])
	if !player.vaping_sound.playing:
		player.vaping_sound.play()


static func exhale_vape(player: Player) -> void:
	player.vape_cloud_index = (player.vape_cloud_index + 1) % 4
	var vape_cloud: GPUParticles3D = player.VAPE_CLOUDS.get_child(player.vape_cloud_index)
	vape_cloud.amount_ratio = clamp(remap(player.VAPE_TIMER.time_left, 0.0, 3.0, 1.0, 0.2), 0.2, 1.0)
	player.LOCAL_VAPE_CLOUD.amount_ratio = clamp(remap(player.VAPE_TIMER.time_left, 0.0, 3.0, 1.0, 0.2), 0.2, 1.0)
	vape_cloud.restart()
	vape_cloud.emitting = true
	player.vape_exhale.play()
	player.LOCAL_VAPE_CLOUD.restart()
	player.LOCAL_VAPE_CLOUD.emitting = true


static func player_eat(player: Player) -> void:
	player.FOOD_REFERENCE.position.y = player.food_ref_at_start.y
	player.FOOD_REFERENCE.rotation.x = 0.0
	var eating_time: float = 1.0
	if !player.eating and player.food_tween and player.food_tween.is_valid():
		player.food_tween.kill()
	if player.HAND.get_child_count() > 0 and player.HAND.get_child(0) is Consumable:
		eating_time = player.HAND.get_child(0).EATING_TIME
	if player.food_tween:
		player.food_tween.kill()
		player.food_tween = null
	if player.HAND.get_child_count() > 0 and player.HAND.get_child(0) is Consumable and player.HAND.get_child(0) is not Beverage:
		player.food_tween = player.get_tree().create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(false).set_loops(8)
		if player.eating:
			player.munching.play()
			player.food_tween.tween_property(player.FOOD_REFERENCE, "position:y", player.food_ref_at_start.y + 0.03, eating_time / 16.0)
			player.food_tween.tween_property(player.FOOD_REFERENCE, "position:y", player.food_ref_at_start.y, eating_time / 16.0)
			await player.food_tween.finished
		else:
			player.munching.stop()
	elif player.HAND.get_child_count() > 0 and player.HAND.get_child(0) is Consumable:
		player.food_tween = player.get_tree().create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_parallel(true)
		if player.eating:
			player.coffee_slurp.play()
			player.food_tween.tween_property(player.FOOD_REFERENCE, "position:y", player.food_ref_at_start.y + 0.03, eating_time)
			player.food_tween.tween_property(player.FOOD_REFERENCE, "rotation_degrees:x", 60.0, eating_time)
			await player.food_tween.finished
		else:
			player.coffee_slurp.stop()
	if player.food_tween:
		player.food_tween.kill()
		player.food_tween = null
	if player.HAND.get_child_count() > 0 and player.HAND.get_child(0) is Consumable and !player.food_tween and player.eating:
		player.HAND.get_child(0).eat()
		player.eating = false
