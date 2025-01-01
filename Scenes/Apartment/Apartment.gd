extends GameScene

@onready var your_floor: Node3D = $YourFloor
@onready var main_hallway: Node3D = $YourFloor/MainHallway
@onready var left_hallway: Node3D = $YourFloor/LeftHallway
@onready var right_hallway: Node3D = $YourFloor/RightHallway
@onready var ground_floor: Node3D = $GroundFloor
@onready var ground_floor_left_hallway: Node3D = $GroundFloor/LeftHallway
@onready var ground_floor_right_hallway: Node3D = $GroundFloor/RightHallway
@onready var your_floor_area: Area3D = $YourFloor/Area3D
@onready var ground_floor_area: Area3D = $GroundFloor/Area3D
@onready var building: MeshInstance3D = $Outside/Building
@onready var building_inside: MeshInstance3D = $Outside/Building/BuildingInside
@onready var apartment_area: Area3D = $YourFloor/Apartment/Area3D
@onready var buildings: Node3D = $Buildings

func _process(delta: float) -> void:
	#super._process(delta)
	var building_fade_min_distance : float = 200
	var building_fade_max_distance : float = 75
	buildings.global_position = player.global_position
	if player in your_floor_area.get_overlapping_bodies():
		building.global_position.z = 4.0
		ground_floor.hide()
		your_floor.show()
		ground_floor_left_hallway.hide()
		ground_floor_right_hallway.hide()
		building_fade_min_distance = 70
		building_fade_max_distance = 0
		buildings.hide()
		world_environment.environment.fog_height_density = 0
		if player in apartment_area.get_overlapping_bodies():
			left_hallway.hide()
			right_hallway.hide()
		else:
			left_hallway.show()
			right_hallway.show()
	elif player in ground_floor_area.get_overlapping_bodies():
		building.global_position.z = -25.576
		ground_floor.show()
		your_floor.hide()
		ground_floor_left_hallway.show()
		ground_floor_right_hallway.show()
		buildings.show()
		world_environment.environment.fog_height_density = -0.03
	else:
		building.global_position.z = -25.576
		ground_floor.show()
		your_floor.hide()
		ground_floor_left_hallway.hide()
		ground_floor_right_hallway.hide()
		buildings.show()
		world_environment.environment.fog_height_density = -0.03
	building.material_override.distance_fade_min_distance = building_fade_min_distance
	building.material_override.distance_fade_max_distance = building_fade_max_distance
	building_inside.material_override.distance_fade_min_distance = building_fade_min_distance
	building_inside.material_override.distance_fade_max_distance = building_fade_max_distance
