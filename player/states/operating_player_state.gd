class_name OperatingPlayerState
extends PlayerMovementState

var operable : Operable
var entering : bool = true
var in_position : bool = false
var hold_ready : bool = false
var going_into_menu : bool = false
var previous_player_state

func enter(argument = null) -> void:
	super.enter(argument)
	previous_player_state = PLAYER.current_state
	PLAYER.current_state = PLAYER.OPERATING
	hold_ready = false
	operable = argument["operable"]
	PLAYER.operable = argument["operable"]
	if !state_args.has("enter_duration"):
		state_args["enter_duration"] = 0.5
	if !state_args.has("exit_duration"):
		state_args["exit_duration"] = 0.5
	if !state_args.has("initial_position"):
		state_args["initial_position"] = PLAYER.CAMERA_CONTROLLER.global_position
	if !state_args.has("initial_basis"):
		state_args["initial_basis"] = PLAYER.CAMERA_CONTROLLER.global_basis
	if !state_args.has("initial_fov"):
		state_args["initial_fov"] = PLAYER.CAMERA.fov
	if !state_args.has("custom_fov"):
		if operable.custom_fov:
			state_args["custom_fov"] = operable.custom_fov
		else:
			state_args["custom_fov"] = state_args["initial_fov"]
	PLAYER.can_interact = false
	PLAYER.can_eat = false
	entering = true
	if previous_player_state != PLAYER.IN_MENU:
		operable.entering.emit()
	if !operable.can_use_items:
		match PLAYER.HAND.get_child_count():
			1:
				PLAYER.INVENTORY_INTERFACE.pick_up(PLAYER.HAND.get_child(0))
			2:
				PLAYER.INVENTORY_INTERFACE.pick_up(PLAYER.HAND.get_child(0))
				PLAYER.HAND.get_child(1).queue_free()
	move_camera(entering)
	
func exit(argument = null) -> void:
	if !going_into_menu:
		operable.exited.emit()
		PLAYER.CAMERA_CONTROLLER.global_position = state_args["initial_position"]
		PLAYER.CAMERA_CONTROLLER.global_basis = state_args["initial_basis"]
		PLAYER.CAMERA.fov = state_args["initial_fov"]
		PLAYER.operable = null
		state_args = {}
	else:
		going_into_menu = false
	
func physics_update(delta) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	PLAYER.velocity = Vector3.ZERO

	if Input.is_action_just_pressed("jump") and entering and in_position and Dialogic.current_timeline == null:
		begin_exit()
	
	if entering and in_position:
		PLAYER.CAMERA_CONTROLLER.global_position = lerp(PLAYER.CAMERA_CONTROLLER.global_position, operable.LOOK_FROM.global_position, delta * 15)
	
	if operable.can_enter_menus and entering and in_position:
		if Input.is_action_just_pressed("inventory"):
			going_into_menu = true
			transition.emit("InMenuPlayerState", {"menu" : "inventory", "operable" : operable})
		if hold_ready and Input.is_action_just_pressed("ui_place_one") and PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Phone:
			going_into_menu = true
			transition.emit("InMenuPlayerState", {"menu" : "phone", "operable" : operable})
		if !Input.is_action_pressed("ui_place_one"):
			hold_ready = true
		

func begin_exit() -> void:
	entering = false
	operable.exiting.emit()
	in_position = false
	move_camera(entering)

func is_in_position() -> bool:
	return entering and in_position

func move_camera(is_entering : bool) -> void:
	if is_entering:
		var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
		tween.tween_property(PLAYER.CAMERA_CONTROLLER, "global_position", operable.LOOK_FROM.global_position, state_args["enter_duration"])
		tween.tween_property(PLAYER.CAMERA_CONTROLLER, "global_basis", operable.LOOK_FROM.global_basis, state_args["enter_duration"])
		tween.tween_property(PLAYER.CAMERA, "fov", state_args["custom_fov"], state_args["enter_duration"])
		await get_tree().create_timer(state_args["enter_duration"]).timeout
		in_position = true
		if previous_player_state != PLAYER.IN_MENU:
			operable.entered.emit()
	else:
		var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
		tween.tween_property(PLAYER.CAMERA_CONTROLLER, "global_position", state_args["initial_position"], state_args["exit_duration"])
		tween.tween_property(PLAYER.CAMERA_CONTROLLER, "global_basis", state_args["initial_basis"], state_args["exit_duration"])
		tween.tween_property(PLAYER.CAMERA, "fov", state_args["initial_fov"], state_args["exit_duration"])
		tween.tween_callback(Callable(transition.emit).bind("IdlePlayerState")).set_delay(state_args["exit_duration"])
