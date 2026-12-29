class_name WorkerIdentity
extends Resource

@export var worker_id : int = 12345
@export var f_name : String = "John"
@export var l_name : String = "Doe"
@export_enum("Male", "Female") var gender : int = 0
@export var nationality : String = "American"
@export var dob : String = "01/01/2000"
@export var started : String = "01/01/2030"
@export_enum("Active", "Terminated") var status : int = 0
@export var profile : Texture2D
@export var model_scene : PackedScene
@export var stationed : int = 0
@export var clocked_in : bool = false
@export var on_station_floor : bool = false
