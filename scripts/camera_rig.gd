extends Node3D

## Camera rig for the player.
## The SpringArm3D keeps the third-person camera from clipping through geometry.

@export_range(1.0, 10.0, 0.1) var third_person_distance: float = 4.6
@export_range(0.05, 1.0, 0.05) var first_person_distance: float = 0.12
@export var camera_collision_mask: int = 1

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D

var is_first_person: bool = false


func _ready() -> void:
	# The arm extends behind the player (+Z); the camera faces forward (-Z).
	spring_arm.rotation.y = PI
	spring_arm.spring_length = third_person_distance
	spring_arm.collision_mask = camera_collision_mask
	camera.rotation.y = PI
	camera.current = true


func toggle_pov() -> bool:
	is_first_person = not is_first_person
	spring_arm.spring_length = first_person_distance if is_first_person else third_person_distance
	return is_first_person


func set_pov(first_person: bool) -> void:
	is_first_person = first_person
	spring_arm.spring_length = first_person_distance if is_first_person else third_person_distance


func is_first_person_active() -> bool:
	return is_first_person
