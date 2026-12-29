extends Application

@onready var background: TextureRect = $Background
@onready var video_stream_player: VideoStreamPlayer = $Background/VideoStreamPlayer
@onready var skip_button: Button = $Background/Skip
@onready var replay_button: Button = $Background/Replay

const MONDAY_PATH := "res://shared/videos/monday.ogv"
const TUESDAY_PATH := "res://shared/videos/tuesday.ogv"
const WEDNESDAY_PATH := "res://shared/videos/wednesday.ogv"
const THURSDAY_PATH := "res://shared/videos/thursday.ogv"
const FRIDAY_PATH := "res://shared/videos/friday.ogv"

const PLACEHOLDER_DIR := "res://desktop_os/applications/daily_briefing/placeholders/"

func _ready() -> void:
	video_stream_player.finished.connect(finished_briefing)
	skip_button.pressed.connect(skipped)
	replay_button.pressed.connect(replay)
	match Global.day:
		Global.DAYS.MONDAY:
			video_stream_player.stream = _load_briefing_video(MONDAY_PATH, "monday.ogv")
		Global.DAYS.TUESDAY:
			video_stream_player.stream = _load_briefing_video(TUESDAY_PATH, "tuesday.ogv")
		Global.DAYS.WEDNESDAY:
			video_stream_player.stream = _load_briefing_video(WEDNESDAY_PATH, "wednesday.ogv")
		Global.DAYS.THURSDAY:
			video_stream_player.stream = _load_briefing_video(THURSDAY_PATH, "thursday.ogv")
		Global.DAYS.FRIDAY:
			video_stream_player.stream = _load_briefing_video(FRIDAY_PATH, "friday.ogv")
	if video_stream_player.stream:
		video_stream_player.play()
	else:
		finished_briefing()

func _load_briefing_video(primary_path: String, placeholder_filename: String) -> VideoStream:
	if ResourceLoader.exists(primary_path):
		var primary_stream := load(primary_path) as VideoStream
		if primary_stream:
			return primary_stream
	var placeholder_path := PLACEHOLDER_DIR + placeholder_filename
	if ResourceLoader.exists(placeholder_path):
		push_warning("DailyBriefing: '%s' not found; using placeholder '%s'." % [primary_path, placeholder_path])
		return load(placeholder_path) as VideoStream
	push_warning("DailyBriefing: Neither '%s' nor placeholder '%s' found." % [primary_path, placeholder_path])
	return null
	
func _process(delta) -> void:
	var scale_x = background.size.x / video_stream_player.size.x
	var scale_y = background.size.y / video_stream_player.size.y
	if scale_x < scale_y:
		video_stream_player.scale = scale_x * Vector2.ONE
	else:
		video_stream_player.scale = scale_y * Vector2.ONE
	video_stream_player.position = (background.size - (video_stream_player.size * video_stream_player.scale)) / 2.0

func finished_briefing() -> void:
	TaskManager.complete_task("daily_briefing")
	container.minimize_button.show()
	container.maximize_button.show()
	container.close_button.show()
	container.can_move = true
	container.can_resize = true
	replay_button.show()

func replay() -> void:
	replay_button.hide()
	skip_button.show()
	if video_stream_player.stream:
		video_stream_player.play()

func skipped() -> void:
	video_stream_player.stop()
	skip_button.hide()
	finished_briefing()
