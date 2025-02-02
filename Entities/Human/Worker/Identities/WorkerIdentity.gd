class_name WorkerIdentity
extends Resource

@export var worker_id : int = 12345
@export var f_name : String = "John"
@export var l_name : String = "Doe"
@export_enum("Male", "Female") var gender : int = 0
@export var age : int = 35
@export var nationality : String = "American"
@export var profile : Texture2D
@export var model_scene : PackedScene
