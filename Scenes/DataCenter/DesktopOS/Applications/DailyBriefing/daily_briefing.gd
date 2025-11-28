extends Application

@onready var background: TextureRect = $Background
@onready var video_stream_player: VideoStreamPlayer = $Background/VideoStreamPlayer
@onready var skip_button: Button = $Background/Skip
@onready var replay_button: Button = $Background/Replay

const MONDAY = preload("res://Videos/monday.ogv")
const TUESDAY = preload("res://Videos/tuesday.ogv")
const WEDNESDAY = preload("res://Videos/wednesday.ogv")
const THURSDAY = preload("res://Videos/thursday.ogv")
const FRIDAY = preload("res://Videos/friday.ogv")

func _ready():
	video_stream_player.finished.connect(finished_briefing)
	skip_button.pressed.connect(skipped)
	replay_button.pressed.connect(replay)
	match Global.day:
		Global.DAYS.MONDAY:
			video_stream_player.stream = MONDAY
		Global.DAYS.TUESDAY:
			video_stream_player.stream = TUESDAY
		Global.DAYS.WEDNESDAY:
			video_stream_player.stream = WEDNESDAY
		Global.DAYS.THURSDAY:
			video_stream_player.stream = THURSDAY
		Global.DAYS.FRIDAY:
			video_stream_player.stream = FRIDAY
	video_stream_player.play()
	
func _process(delta):
	var scale_x = background.size.x / video_stream_player.size.x
	var scale_y = background.size.y / video_stream_player.size.y
	if scale_x < scale_y:
		video_stream_player.scale = scale_x * Vector2.ONE
	else:
		video_stream_player.scale = scale_y * Vector2.ONE
	video_stream_player.position = (background.size - (video_stream_player.size * video_stream_player.scale)) / 2.0

func finished_briefing():
	TaskManager.complete_task("daily_briefing")
	container.minimize_button.show()
	container.maximize_button.show()
	container.close_button.show()
	container.can_move = true
	container.can_resize = true
	replay_button.show()

func replay():
	replay_button.hide()
	skip_button.show()
	video_stream_player.play()

func skipped():
	video_stream_player.stop()
	skip_button.hide()
	finished_briefing()
