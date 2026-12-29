## Automated Headless Test Runner for Pseudotopia.
##
## Executes unit test suites verifying core singletons, time dilation,
## task lifecycle management, UI presenters, and settings persistence.
extends SceneTree

var total_tests: int = 0
var passed_tests: int = 0
var failed_tests: int = 0

var global_inst: Node
var task_manager_inst: Node
var settings_manager_inst: Node

func _initialize() -> void:
	print("==================================================")
	print("  Pseudotopia Automated Headless Test Suite")
	print("==================================================")
	UserDataPaths.prepare()
	if not UserDataPaths.is_isolated():
		printerr("TEST SUITE ABORTED: user:// isolation is not active.")
		quit(1)
		return
	print("Isolated user data root: %s" % UserDataPaths.TEST_ROOT)
	print("Real user data dir: %s" % OS.get_user_data_dir())

	global_inst = root.get_node_or_null("Global")
	task_manager_inst = root.get_node_or_null("TaskManager")
	settings_manager_inst = root.get_node_or_null("SettingsManager")
	if global_inst == null or task_manager_inst == null or settings_manager_inst == null:
		printerr("TEST SUITE ABORTED: expected autoloads not mounted.")
		quit(1)
		return
	# Ensure sandboxed paths even if an autoload initialized earlier.
	global_inst.video_settings_path = UserDataPaths.resolve(global_inst.video_settings_path)
	global_inst.game_settings_path = UserDataPaths.resolve(global_inst.game_settings_path)
	global_inst.global_save_path = UserDataPaths.resolve(global_inst.global_save_path)
	settings_manager_inst.video_settings_path = UserDataPaths.resolve(settings_manager_inst.video_settings_path)

	run_all_tests()

	print("--------------------------------------------------")
	print("Results: %d total, %d passed, %d failed" % [total_tests, passed_tests, failed_tests])
	print("==================================================")

	if failed_tests > 0:
		print("TEST SUITE FAILED!")
		quit(1)
	else:
		print("ALL TEST SUITES PASSED SUCCESSFULLY!")
		quit(0)

func run_all_tests() -> void:
	test_game_time_formatting()
	test_task_manager_lifecycle()
	test_task_presenter()
	test_global_calendar_and_persistence()
	test_settings_manager_defaults()
	test_pre_move_save_fixtures()
	test_decouple_level_registry_and_global_level()
	test_decouple_elevator_signals()
	test_decouple_maps_and_date_time()
	test_decouple_null_level_safety()
	test_decouple_wired_exports()
	test_typing_and_split_modules()

func assert_test(condition: bool, test_name: String) -> void:
	total_tests += 1
	if condition:
		passed_tests += 1
		print("  [PASS] %s" % test_name)
	else:
		failed_tests += 1
		printerr("  [FAIL] %s" % test_name)

# -----------------------------------------------------------------------------
# 1. GameTime Unit Tests
# -----------------------------------------------------------------------------
func test_game_time_formatting() -> void:
	print("\nRunning GameTime Suite...")
	
	# Test morning format
	var morning := Vector2(30, 6)
	assert_test(GameTime.format(morning) == "6:30", "GameTime.format(6:30) == '6:30'")
	assert_test(GameTime.period(morning) == "AM", "GameTime.period(6:30) == 'AM'")
	assert_test(GameTime.format_with_period(morning) == "6:30 AM", "GameTime.format_with_period(6:30) == '6:30 AM'")
	
	# Test afternoon leading zero format
	var afternoon := Vector2(5, 14)
	assert_test(GameTime.format(afternoon) == "2:05", "GameTime.format(14:05) == '2:05'")
	assert_test(GameTime.period(afternoon) == "PM", "GameTime.period(14:05) == 'PM'")
	assert_test(GameTime.format_with_period(afternoon) == "2:05 PM", "GameTime.format_with_period(14:05) == '2:05 PM'")
	
	# Test midnight format (0:00 -> 12:00 AM)
	var midnight := Vector2(0, 0)
	assert_test(GameTime.format(midnight) == "12:00", "GameTime.format(0:00) == '12:00'")
	assert_test(GameTime.period(midnight) == "AM", "GameTime.period(0:00) == 'AM'")

# -----------------------------------------------------------------------------
# 2. TaskManager Unit Tests
# -----------------------------------------------------------------------------
func test_task_manager_lifecycle() -> void:
	print("\nRunning TaskManager Suite...")
	
	task_manager_inst.clear_tasks()
	assert_test(task_manager_inst.active_task_instances.is_empty(), "TaskManager starts with 0 active tasks")
	
	# Create task instance
	var instance_id = task_manager_inst.create_task_instance("buy_coffee")
	assert_test(instance_id != null and instance_id > 0, "Task instance ID generated successfully")
	assert_test(not task_manager_inst.can_travel(), "can_travel is false when travel-required task is incomplete")
	
	# Check incomplete task retrieval
	var first_inc = task_manager_inst.get_first_incomplete_task()
	assert_test(first_inc != null and first_inc.get("instance_id") == instance_id, "get_first_incomplete_task returns active instance")
	
	# Create second task with custom data
	var custom_id = task_manager_inst.create_task_instance("clean_up_mess_server_room", {"current_floor": 4})
	assert_test(custom_id != null, "Custom payload task instance created")
	var custom_task = task_manager_inst.get_task_instance(custom_id)
	assert_test(custom_task.get("current_floor") == 4, "Custom data payload preserved in task instance")
	
	# Complete travel task
	task_manager_inst.complete_task("buy_coffee", false, true)
	var completed_coffee = task_manager_inst.get_task_instance(instance_id)
	assert_test(completed_coffee.get("completed") == true, "complete_task sets completed to true")
	assert_test(completed_coffee.get("correctly_completed") == true, "complete_task sets correctly_completed")
	assert_test(task_manager_inst.can_travel(), "can_travel is true once travel-required task is completed")
	
	# Task query by template
	var mess_tasks = task_manager_inst.get_active_tasks_by_template("clean_up_mess_server_room", true)
	assert_test(mess_tasks.size() == 1, "get_active_tasks_by_template returns matching incomplete tasks")
	
	# Clean up
	task_manager_inst.clear_tasks()
	assert_test(task_manager_inst.active_task_instances.is_empty(), "TaskManager.clear_tasks cleans all instances")

# -----------------------------------------------------------------------------
# 3. TaskPresenter Unit Tests
# -----------------------------------------------------------------------------
func test_task_presenter() -> void:
	print("\nRunning TaskPresenter Suite...")
	
	var empty_res := TaskPresenter.format({})
	assert_test(empty_res["title"] == "" and empty_res["body"] == "", "TaskPresenter formats empty dictionary cleanly")
	
	var standard_task := {
		"template_id": "wake_up",
		"name": "Wake Up",
		"description": "Get out of bed."
	}
	var formatted := TaskPresenter.format(standard_task)
	assert_test(formatted["title"] == "Wake Up", "TaskPresenter retains standard title")
	assert_test(formatted["body"] == "Get out of bed.", "TaskPresenter retains standard description")
	
	var dynamic_task := {
		"template_id": "clean_up_mess_server_room",
		"name": "Clean Up the Mess on Floor #",
		"description": "Someone made a mess.",
		"current_floor": 3
	}
	var dynamic_formatted := TaskPresenter.format(dynamic_task)
	assert_test(dynamic_formatted["title"] == "Clean Up the Mess on Floor #3", "TaskPresenter injects dynamic current_floor")

# -----------------------------------------------------------------------------
# 4. Global Calendar & Persistence Unit Tests
# -----------------------------------------------------------------------------
func test_global_calendar_and_persistence() -> void:
	print("\nRunning Global Suite...")
	
	assert_test(global_inst.DAYS.MONDAY == 0, "Global.DAYS.MONDAY is 0")
	assert_test(global_inst.DAYS.SUNDAY == 6, "Global.DAYS.SUNDAY is 6")
	
	global_inst.day = global_inst.DAYS.WEDNESDAY
	global_inst.night = true
	assert_test(global_inst.day == global_inst.DAYS.WEDNESDAY, "Global day modified to Wednesday")
	assert_test(global_inst.night == true, "Global night phase enabled")
	
	# Test settings save/load
	var test_settings := {"test_key": "test_val", "volume": 0.8}
	global_inst.save_game_settings(test_settings)
	var loaded = global_inst.load_game_settings()
	assert_test(loaded is Dictionary and loaded.get("test_key") == "test_val", "Global game settings roundtrip serialization")

# -----------------------------------------------------------------------------
# 5. SettingsManager Unit Tests
# -----------------------------------------------------------------------------
func test_settings_manager_defaults() -> void:
	print("\nRunning SettingsManager Suite...")
	
	var defaults = settings_manager_inst.get_default_settings()
	assert_test(defaults.has("window_width") and defaults["window_width"] == 1152, "Default window width is 1152")
	assert_test(defaults.has("window_height") and defaults["window_height"] == 648, "Default window height is 648")
	assert_test(defaults.has("gui_scale") and defaults["gui_scale"] == 1.0, "Default GUI scale is 1.0")
	assert_test(defaults.has("vsync_mode"), "Default settings contains vsync_mode")

# -----------------------------------------------------------------------------
# 6. Pre-move save fixtures
# -----------------------------------------------------------------------------
func _copy_fixture(name: String, dest_name: String = "") -> void:
	var src := "res://tests/fixtures/saves/pre_move/%s" % name
	var dest := UserDataPaths.resolve("user://%s" % (dest_name if dest_name else name))
	var bytes := FileAccess.get_file_as_bytes(src)
	var file := FileAccess.open(dest, FileAccess.WRITE)
	file.store_buffer(bytes)

func test_pre_move_save_fixtures() -> void:
	print("\nRunning Pre-move Save Fixture Suite...")
	assert_test(FileAccess.file_exists("res://tests/fixtures/saves/pre_move/global_save.tres"), "Pre-move global save fixture exists")

	_copy_fixture("game_settings.tres")
	var game_settings = global_inst.load_game_settings()
	assert_test(game_settings is Dictionary, "Old game settings load as a Dictionary")
	assert_test(game_settings.get("fov") == 82.0, "Old game settings keep fov")
	assert_test(game_settings.get("sensitivity") == 0.42, "Old game settings keep sensitivity")
	assert_test(game_settings.get("fixture_marker") == "pre-move-game-settings", "Old game settings keep fixture marker")

	_copy_fixture("video_settings.tres")
	var video_settings = global_inst.load_video_settings()
	assert_test(video_settings is Dictionary, "Old video settings load as a Dictionary")
	assert_test(video_settings.get("window_width") == 1280, "Old video settings keep window width")
	assert_test(video_settings.get("gui_scale") == 1.25, "Old video settings keep GUI scale")

	var expected := {
		"global_save_apartment.tres": ["res://levels/apartment/apartment.tscn", 0, false],
		"global_save_cafe.tres": ["res://levels/cafe/cafe.tscn", 2, true],
		"global_save_data_center.tres": ["res://levels/data_center/data_center.tscn", 3, false],
	}
	for fixture_name in expected.keys():
		_copy_fixture(fixture_name, "global_save.tres")
		var loaded = global_inst.load_global()
		assert_test(loaded is Dictionary and not loaded.is_empty(), "%s loads without reset" % fixture_name)
		assert_test(loaded.get("current_scene") == expected[fixture_name][0], "%s translates current_scene" % fixture_name)
		assert_test(loaded.get("day") == expected[fixture_name][1], "%s keeps day" % fixture_name)
		assert_test(loaded.get("night") == expected[fixture_name][2], "%s keeps night" % fixture_name)

	for level_save in ["apartment_save.tres", "cafe_save.tres", "data_center_save.tres"]:
		var fixture_path := "res://tests/fixtures/saves/pre_move/%s" % level_save
		var file := FileAccess.open(fixture_path, FileAccess.READ)
		var raw = file.get_var()
		var translated = global_inst.translate_save_value(raw)
		assert_test(translated is Dictionary, "%s loads as a Dictionary" % level_save)
		assert_test(translated.get("player_balance") == raw.get("player_balance"), "%s keeps player balance" % level_save)
		assert_test(translated.get("player_inventory") == raw.get("player_inventory"), "%s keeps inventory titles and quantities" % level_save)
		assert_test(translated.get("employees_terminated") == raw.get("employees_terminated"), "%s keeps terminated employees" % level_save)
		var marker := str(translated.get("fixture_marker"))
		assert_test(marker.begins_with("res://levels/"), "%s translates embedded scene path" % level_save)
		var inventory: Array = translated.get("player_inventory")
		assert_test(inventory.size() > 0 and inventory[0] is Dictionary and inventory[0].get("item") == "Apple", "%s keeps first inventory item title" % level_save)
		var goop = inventory[6]
		assert_test(goop is Dictionary and goop.get("item") == "Goop Bar" and goop.get("item_custom_data").get("level") == 0.5, "%s keeps Goop Bar custom data" % level_save)

# -----------------------------------------------------------------------------
# 7. Decouple: LevelRegistry, Global.level, Elevator signals, Maps, DateTime
# -----------------------------------------------------------------------------
func test_decouple_level_registry_and_global_level() -> void:
	print("\nRunning Decouple LevelRegistry & Global.level Suite...")
	assert_test(LevelRegistry.is_playable_level(LevelRegistry.APARTMENT), "Apartment is playable")
	assert_test(LevelRegistry.is_playable_level(LevelRegistry.CAFE), "Cafe is playable")
	assert_test(LevelRegistry.is_playable_level(LevelRegistry.DATA_CENTER), "DataCenter is playable")
	assert_test(not LevelRegistry.is_playable_level(LevelRegistry.MAIN_MENU), "MainMenu is not playable")
	assert_test(not LevelRegistry.is_playable_level(LevelRegistry.THE_END), "TheEnd is not playable")
	assert_test(not LevelRegistry.is_playable_level(LevelRegistry.DATE_TIME), "DateTime is not playable")

	var gs_script := load("res://core/game_scene.gd") as Script
	var level_a: Node = gs_script.new()
	var level_b: Node = gs_script.new()
	global_inst.level = null
	level_a._enter_tree()
	assert_test(global_inst.level == level_a, "GameScene._enter_tree sets Global.level to level_a")
	level_b._enter_tree()
	assert_test(global_inst.level == level_b, "Switching to level_b updates Global.level")
	level_a._exit_tree()
	assert_test(global_inst.level == level_b, "Old level_a._exit_tree does not clear level_b")
	level_a._enter_tree()
	assert_test(global_inst.level == level_a, "Switching back to level_a updates Global.level")
	level_b._exit_tree()
	assert_test(global_inst.level == level_a, "Old level_b._exit_tree does not clear level_a")
	level_a._exit_tree()
	assert_test(global_inst.level == null, "Active level._exit_tree clears Global.level to null")
	level_a.free()
	level_b.free()

func test_decouple_elevator_signals() -> void:
	print("\nRunning Decouple Elevator Signals Suite...")
	var elevator_scene := load("res://levels/apartment/elevator/elevator.tscn") as PackedScene
	assert_test(elevator_scene != null, "Elevator scene loads")
	if elevator_scene == null:
		return
	var elev: Node = elevator_scene.instantiate()
	assert_test(elev.has_signal("player_arrived"), "Elevator defines player_arrived signal")
	assert_test(elev.has_signal("player_departed"), "Elevator defines player_departed signal")
	var arrived_floors: Array[int] = []
	var departed_count: Array[int] = [0]
	elev.player_arrived.connect(func(f: int) -> void: arrived_floors.append(f))
	elev.player_departed.connect(func() -> void: departed_count[0] += 1)
	elev.player_arrived.emit(1)
	elev.player_departed.emit()
	assert_test(arrived_floors.size() == 1 and arrived_floors[0] == 1, "player_arrived passes station_floor")
	assert_test(departed_count[0] == 1, "player_departed emits cleanly")
	elev.free()

func test_decouple_maps_and_date_time() -> void:
	print("\nRunning Decouple Maps & DateTime Suite...")
	assert_test(LevelRegistry.time_label_for(LevelRegistry.APARTMENT, false) == "7:30am", "Apartment day time label")
	assert_test(LevelRegistry.time_label_for(LevelRegistry.APARTMENT, true) == "9:00pm", "Apartment night time label")
	assert_test(LevelRegistry.time_label_for(LevelRegistry.CAFE, false) == "7:50am", "Cafe day time label")
	assert_test(LevelRegistry.time_label_for(LevelRegistry.CAFE, true) == "6:08pm", "Cafe night time label")
	assert_test(LevelRegistry.time_label_for(LevelRegistry.DATA_CENTER, false) == "7:58am", "DataCenter day time label")
	assert_test(LevelRegistry.time_label_for(LevelRegistry.DATA_CENTER, true) == "7:58am", "DataCenter night time label")
	assert_test(LevelRegistry.time_label_for(LevelRegistry.MAIN_MENU, false) == "", "Unknown scene returns empty time label")

	var maps_scene := load("res://phone_os/apps/maps/maps.tscn") as PackedScene
	assert_test(maps_scene != null, "Maps scene loads")
	if maps_scene != null:
		var maps: Control = maps_scene.instantiate()
		maps.utopi_apartments = maps.get_node("Destinations/UtopiApartments")
		maps.utopi_data_center = maps.get_node("Destinations/UtopiDataCenter")
		maps.cafe_sairas = maps.get_node("Destinations/CafeSairas")
		maps.destinations = maps.get_node("Destinations")
		maps.disclaimer = maps.get_node("Disclaimer")
		var player_script := load("res://player/player.gd") as Script
		var dummy_player: Node = player_script.new()
		maps.player = dummy_player
		global_inst.level = null
		maps.visible = true
		maps._process(0.016)
		assert_test(maps.utopi_apartments.disabled and maps.utopi_data_center.disabled and maps.cafe_sairas.disabled, "Maps disables all buttons when Global.level is null")
		dummy_player.free()
		maps.free()

func test_decouple_null_level_safety() -> void:
	print("\nRunning Decouple Null-Level Safety Suite...")
	global_inst.level = null
	global_inst.save_global()
	var saved = global_inst.load_global()
	assert_test(saved is Dictionary and saved.get("current_scene") == LevelRegistry.APARTMENT, "save_global defaults to Apartment when Global.level is null")
	global_inst.close_out_inventory()
	assert_test(true, "close_out_inventory is safe when Global.level is null")
	var tid = task_manager_inst.create_task_instance("clock_in")
	assert_test(tid != null, "TaskManager.create_task_instance is safe when Global.level is null")
	var door_script := load("res://core/door.gd") as Script
	var door: Node = door_script.new()
	door.toggle_door()
	assert_test(door.open, "Door.toggle_door is safe when Global.level is null")
	door.free()
	var interact_script := load("res://core/interactable.gd") as Script
	var interactable: Node = interact_script.new()
	interactable._ready()
	assert_test(interactable.current_scene == null and interactable.PLAYER == null, "Interactable._ready leaves refs null when Global.level is null")
	interactable.free()

func test_decouple_wired_exports() -> void:
	print("\nRunning Decouple Wired Exports Suite...")
	var stocks_ps := load("res://desktop_os/applications/stocks/stocks.tscn") as PackedScene
	var stocks: Node = stocks_ps.instantiate()
	var idx_a: Node = stocks.get_node("IndexAContainer/IndexA")
	assert_test(idx_a.stocks != null and idx_a.panel != null and idx_a.max_label != null and idx_a.value_label != null, "Stocks IndexA exports are wired")
	var idx_sel: Node = stocks.get_node("InvisibleContainer/IndexSelector")
	assert_test(idx_sel.index_a != null and idx_sel.index_b != null and idx_sel.index_c != null and idx_sel.stocks != null, "Stocks IndexSelector exports are wired")
	stocks.free()

	var hoff_ps := load("res://entities/human/logan_hoffman/homeless_hoffman/homeless_hoffman.tscn") as PackedScene
	var hoff: Node = hoff_ps.instantiate()
	var hoff_rb: Node = hoff.get_node("HomelessHoffman")
	assert_test(hoff_rb.animation_player != null and hoff_rb.animation_tree != null and hoff_rb.floppy_disk != null, "HomelessHoffman exports are wired")
	hoff.free()

	var player_ps := load("res://player/player.tscn") as PackedScene
	var player: Node = player_ps.instantiate()
	var js: Node = player.get_node("PlayerStateMachine/JumpscarePlayerState")
	assert_test(js.jumpscare != null and js.basement_fall_sound != null, "JumpscarePlayerState exports are wired")
	var sel: Node = player.get_node("UserInterface/InventoryInterface/Selector")
	var psel: Node = player.get_node("UserInterface/InventoryInterface/PrevSelector")
	assert_test(sel.label != null and sel.item_viewer != null and sel.inventory_interface != null, "Selector exports are wired")
	assert_test(psel.label != null and psel.item_viewer != null and psel.inventory_interface != null, "PrevSelector exports are wired")
	var cmd: Node = player.get_node("UserInterface/Cmd")
	assert_test(cmd.player != null and cmd.primary_inventory != null, "Cmd exports are wired")
	var tf: Node = player.get_node("TextFlashes")
	var tf_child: Node = player.get_node("TextFlashes/TextFlash")
	assert_test(tf.user_interface != null and tf_child.user_interface != null, "TextFlashes/TextFlash exports are wired")
	var tut: Node = player.get_node("Tutorial")
	assert_test(tut.reticle != null and tut.operating_player_state != null and tut.player != null, "Tutorial exports are wired")
	player.free()

	var dc_ps := load("res://levels/data_center/data_center.tscn") as PackedScene
	var dc: Node = dc_ps.instantiate()
	assert_test(dc.get_node("NavigationRegion3D/ServerRoom").data_center == dc, "ServerRoom.data_center export wired")
	assert_test(dc.get_node("NavigationRegion3D/UtilityCloset").data_center == dc, "UtilityCloset.data_center export wired")
	assert_test(dc.get_node("NavigationRegion3D/ServerRoom/VendingMachine2").server_room == dc.get_node("NavigationRegion3D/ServerRoom"), "VendingMachine2.server_room export wired")
	dc.free()

	# Verify VendingMachine does not leak temporary drop nodes when stocking shelves/menu
	var orphans_before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var vm_ps := load("res://props/vending_machine/vending_machine.tscn") as PackedScene
	var vm: Node = vm_ps.instantiate()
	var apple_item: Resource = load("res://inventory/items/apple.tres")
	var items_arr: Array[Resource] = []
	for _i in range(6):
		items_arr.append(apple_item)
	vm.available_items.assign(items_arr)
	root.add_child(vm)
	vm.free()
	var orphans_after := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	assert_test(orphans_after - orphans_before == 0, "VendingMachine stocking shelves/menu leaks 0 nodes (delta=%d)" % (orphans_after - orphans_before))

# -----------------------------------------------------------------------------
# 8. Typing & Split Modules (SlopprHandles, DataCenterTasks, Player helpers)
# -----------------------------------------------------------------------------
func test_typing_and_split_modules() -> void:
	print("\nRunning Typing & Split Modules Suite...")
	var handles := load("res://phone_os/apps/sloppr/sloppr_handles.tres") as Resource
	assert_test(handles != null, "SlopprHandles resource loads")
	if handles != null:
		var cats := ["sports","food","fashion","nature","fitness","tech","art","travel","memes","beauty","animals","decor"]
		var all_64 := true
		for c in cats:
			var arr: PackedStringArray = handles.call("get_handles", c)
			if arr.size() != 64:
				all_64 = false
		assert_test(all_64, "All 12 SlopprHandles categories contain 64 handles")
		var unknown_arr: PackedStringArray = handles.call("get_handles", "nonexistent")
		assert_test(unknown_arr.size() == 0, "Unknown SlopprHandles category returns empty array")

	var dct := load("res://levels/data_center/data_center_tasks.gd") as Script
	assert_test(dct != null, "DataCenterTasks script loads")
	if dct != null:
		var shuffled: Array = dct.call("shuffle_no_adjacent_duplicates", ["a", "a", "b", "b", "c", "c"])
		assert_test(shuffled.size() == 6, "shuffle_no_adjacent_duplicates preserves length")
		var no_adj := true
		for i in range(1, shuffled.size()):
			if shuffled[i] == shuffled[i - 1]:
				no_adj = false
		assert_test(no_adj, "shuffle_no_adjacent_duplicates avoids adjacent duplicates")

	var dc_day := load("res://levels/data_center/data_center_day_setup.gd") as Script
	var dc_mess := load("res://levels/data_center/data_center_messes.gd") as Script
	var p_hand := load("res://player/player_hand.gd") as Script
	var p_cons := load("res://player/player_consumables.gd") as Script
	assert_test(dc_day != null and dc_mess != null and p_hand != null and p_cons != null, "All DataCenter/Player split helper scripts load")

