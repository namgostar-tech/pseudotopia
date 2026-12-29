## Resolves persistent user:// paths, with a sandbox for automated tests.
##
## When the headless test runner is executing, every settings and save path is
## redirected under user://pseudotopia_test_isolation/ so a test run never reads
## or writes the player's real settings or saves. Detection uses the process
## command line so isolation is active before autoloads touch disk, including
## editor, CLI, and CI invocations of Tests/test_runner.gd.
class_name UserDataPaths
extends RefCounted

const TEST_ROOT := "user://pseudotopia_test_isolation"
const ISOLATE_ENV := "PSEUDOTOPIA_ISOLATE_USER_DATA"

static var _prepared: bool = false
static var _isolated: Variant = null


static func is_isolated() -> bool:
	if _isolated != null:
		return bool(_isolated)
	_isolated = _detect_isolation()
	return bool(_isolated)


static func prepare() -> void:
	if _prepared:
		return
	_prepared = true
	if not is_isolated():
		return
	_wipe_dir(TEST_ROOT)
	DirAccess.make_dir_recursive_absolute(TEST_ROOT)


static func resolve(path: String) -> String:
	if path.is_empty() or not is_isolated():
		return path
	if not path.begins_with("user://"):
		return path
	var rest := path.substr("user://".length())
	if rest == "pseudotopia_test_isolation" or rest.begins_with("pseudotopia_test_isolation/"):
		return path
	return TEST_ROOT.path_join(rest)


static func _detect_isolation() -> bool:
	if OS.get_environment(ISOLATE_ENV) == "1":
		return true
	for arg in OS.get_cmdline_args():
		if _arg_is_test_runner(arg) or arg == "--isolate-user-data":
			return true
	for arg in OS.get_cmdline_user_args():
		if _arg_is_test_runner(arg) or arg == "--isolate-user-data":
			return true
	return false


static func _arg_is_test_runner(arg: String) -> bool:
	var normalized := arg.replace("\\", "/")
	return normalized.get_file() == "test_runner.gd"


static func _wipe_dir(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var dir := DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry != "." and entry != "..":
			var child := path.path_join(entry)
			if dir.current_is_dir():
				_wipe_dir(child)
			else:
				DirAccess.remove_absolute(child)
		entry = dir.get_next()
	dir.list_dir_end()
	DirAccess.remove_absolute(path)
