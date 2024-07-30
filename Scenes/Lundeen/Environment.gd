extends Node3D

@onready var sun = $SunAngle/DirectionalLight3D
@onready var world_environment : WorldEnvironment = $WorldEnvironment
@onready var sun_sprite = $SunAngle/DirectionalLight3D/SunSprite
@onready var sun_flare_sprite = $SunAngle/DirectionalLight3D/SunFlareSprite

@export var game_time : Vector2
@export var use_global_time : bool
@export var sunrise : Vector2
@export var sunset : Vector2
@export var curve : Curve
@export var top_color : Gradient
@export var bottom_color : Gradient
@export var top_color_foggy : Gradient
@export var bottom_color_foggy : Gradient
@export_range(0.0, 1.0) var fog : float
@export var sun_color : Gradient
@export var sun_sprite_color : Gradient
@export var sun_flare_sprite_color : Gradient

var daylight_factor : float
var daytime : bool
var dawn : bool
var dusk : bool

func _physics_process(delta):
	if use_global_time:
		game_time = get_tree().current_scene.game_time
	var game_minutes = (game_time.x + game_time.y * 60)
	dawn = game_minutes < (sunrise.x + sunrise.y * 60)
	dusk = game_minutes > (sunset.x + sunset.y * 60)
	daytime = !dawn and !dusk
	#Global.debug.add_property("Daylight Factor", daylight_factor, 7)
	if daytime:
		sun.rotation_degrees.x = remap(game_minutes, (sunrise.x + sunrise.y * 60), (sunset.x + sunset.y * 60), 0, -180)
	elif dusk:
		sun.rotation_degrees.x = remap(game_minutes, (sunset.x + sunset.y * 60), 1440, -180, -270)
	else:
		sun.rotation_degrees.x = remap(game_minutes, 0, (sunrise.x + sunrise.y * 60), -270, -360)
	sun_sprite.modulate = sun_sprite_color.sample(daylight_factor)
	sun_flare_sprite.modulate = sun_flare_sprite_color.sample(daylight_factor)
	if sun.rotation_degrees.x < -270:
		daylight_factor = curve.sample(remap(sun.rotation_degrees.x + 360, 10, -190, 0, 1))
	else:
		daylight_factor = curve.sample(remap(sun.rotation_degrees.x, 10, -190, 0, 1))
	sun.light_energy = int((sun.rotation_degrees.x < 0) and (sun.rotation_degrees.x > -180)) * clampf((1.0 - (fog * 4.0)), 0.0, 1.0) * 2.0
	sun.light_color = sun_color.sample(daylight_factor)
	world_environment.environment.volumetric_fog_density = fog * 0.2
	world_environment.environment.sky.sky_material.sky_top_color = top_color.sample(daylight_factor).lerp(top_color_foggy.sample(daylight_factor), fog)
	world_environment.environment.sky.sky_material.sky_horizon_color = bottom_color.sample(daylight_factor).lerp(bottom_color_foggy.sample(daylight_factor), fog)
	world_environment.environment.sky.sky_material.ground_horizon_color = bottom_color.sample(daylight_factor).lerp(bottom_color_foggy.sample(daylight_factor), fog)
