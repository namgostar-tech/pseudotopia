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

func _init() -> void:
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
	
	var global_res = load("res://autoload/global.gd")
	var task_mgr_res = load("res://autoload/task_manager.gd")
	var settings_mgr_res = load("res://autoload/settings_manager.gd")
	
	global_inst = global_res.new()
	task_manager_inst = task_mgr_res.new()
	settings_manager_inst = settings_mgr_res.new()
	# The runner instantiates these nodes itself; remap before any disk I/O in
	# case _enter_tree has not run yet during SceneTree._init().
	global_inst.video_settings_path = UserDataPaths.resolve(global_inst.video_settings_path)
	global_inst.game_settings_path = UserDataPaths.resolve(global_inst.game_settings_path)
	global_inst.global_save_path = UserDataPaths.resolve(global_inst.global_save_path)
	settings_manager_inst.video_settings_path = UserDataPaths.resolve(settings_manager_inst.video_settings_path)
	
	root.add_child(global_inst)
	root.add_child(task_manager_inst)
	root.add_child(settings_manager_inst)
	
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

