extends Node3D

## Camera rig for the player.
## The SpringArm3D keeps the third-person camera from clipping through geometry.

@export_range(1.0, 10.0, 0.1) var third_person_distance: float = 4.6
@export_range(0.05, 1.0, 0.05) var first_person_distance: float = 0.12
@export var camera_collision_mask: int = 1

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D

var is_first_person: bool = true
var body_mesh: MeshInstance3D
var body_character: Node3D
var first_person_arms: Node3D


func _ready() -> void:
	# Rotate the arm behind the player. Keep the camera facing its default -Z direction.
	spring_arm.rotation.y = PI
	spring_arm.spring_length = first_person_distance if is_first_person else third_person_distance
	spring_arm.collision_mask = camera_collision_mask
	camera.rotation = Vector3.ZERO
	camera.current = true
	body_mesh = get_parent().get_node_or_null("BodyMesh") as MeshInstance3D
	body_character = get_parent().get_node_or_null("EngineerCharacter") as Node3D
	first_person_arms = camera.get_node_or_null("FirstPersonArms") as Node3D
	_update_body_visibility()


func toggle_pov() -> bool:
	is_first_person = not is_first_person
	spring_arm.spring_length = first_person_distance if is_first_person else third_person_distance
	_update_body_visibility()
	return is_first_person


func set_pov(first_person: bool) -> void:
	is_first_person = first_person
	spring_arm.spring_length = first_person_distance if is_first_person else third_person_distance
	_update_body_visibility()


func is_first_person_active() -> bool:
	return is_first_person


func _update_body_visibility() -> void:
	# Arms are created by the parent controller after this child enters the tree.
	if not is_instance_valid(first_person_arms):
		first_person_arms = camera.get_node_or_null("FirstPersonArms") as Node3D
	# The capsule is only a collision-era placeholder; show the detailed suit model.
	if is_instance_valid(body_mesh):
		body_mesh.visible = false
	if is_instance_valid(body_character):
		body_character.visible = not is_first_person
	if is_instance_valid(first_person_arms):
		first_person_arms.visible = is_first_person
