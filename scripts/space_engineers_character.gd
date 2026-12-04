extends Node3D
class_name SpaceEngineersCharacter

## AURORA-7 engineer built from a deterministic Node3D hierarchy.
## Meshes are children of their joint pivots; no runtime Skeleton3D or
## BoneAttachment3D binding is required.

const SUIT := Color("#334D63")
const ARMOR := Color("#B7C7D1")
const DARK := Color("#18232B")
const VISOR := Color("#061D2B")
const ORANGE := Color("#F28C28")
const CYAN := Color("#28D7E8")

var gait_time: float = 0.0
var gait_weight: float = 0.0
var left_hip: Node3D
var right_hip: Node3D
var left_knee: Node3D
var right_knee: Node3D
var left_shoulder: Node3D
var right_shoulder: Node3D
var left_elbow: Node3D
var right_elbow: Node3D
var spine: Node3D
var chest: Node3D
var head: Node3D


func _ready() -> void:
	_build_character()


func _process(delta: float) -> void:
	var body := get_parent() as CharacterBody3D
	var horizontal_speed := 0.0
	if is_instance_valid(body):
		horizontal_speed = Vector2(body.velocity.x, body.velocity.z).length()
		if horizontal_speed > 0.08:
			rotation.y = atan2(-body.velocity.x, -body.velocity.z)

	gait_weight = move_toward(gait_weight, 1.0 if horizontal_speed > 0.12 else 0.0, delta * 5.0)
	gait_time += delta * (7.2 if gait_weight > 0.01 else 2.0)
	_apply_gait()


func _build_character() -> void:
	var pelvis := _pivot("Pelvis", self, Vector3(0.0, 0.91, 0.0))
	spine = _pivot("Spine", pelvis, Vector3.ZERO)
	_add_box("TorsoSuit", spine, Vector3(0.39, 0.39, 0.23), SUIT, Vector3(0.0, 0.0, 0.0))

	chest = _pivot("Chest", spine, Vector3(0.0, 0.22, 0.0))
	_add_box("ChestArmor", chest, Vector3(0.43, 0.43, 0.25), ARMOR, Vector3(0.0, 0.015, 0.0))
	_add_box("ChestID", chest, Vector3(0.075, 0.045, 0.018), ORANGE, Vector3(0.13, 0.08, -0.135))
	_add_box("ChestStatus", chest, Vector3(0.045, 0.018, 0.018), CYAN, Vector3(-0.12, 0.08, -0.137))
	_add_box("PelvisArmor", pelvis, Vector3(0.39, 0.23, 0.25), SUIT, Vector3.ZERO)

	var neck := _pivot("Neck", chest, Vector3(0.0, 0.27, 0.0))
	_add_capsule("NeckSeal", neck, 0.075, 0.14, DARK, Vector3.ZERO)
	head = _pivot("Head", neck, Vector3(0.0, 0.13, 0.0))
	_add_sphere("Helmet", head, 0.145, ARMOR, Vector3.ZERO)
	_add_sphere("DarkVisor", head, 0.112, VISOR, Vector3(0.0, 0.01, -0.092))

	left_shoulder = _build_arm("Left", -1.0, chest)
	right_shoulder = _build_arm("Right", 1.0, chest)
	left_elbow = left_shoulder.get_node("Elbow") as Node3D
	right_elbow = right_shoulder.get_node("Elbow") as Node3D

	left_hip = _build_leg("Left", -1.0, pelvis)
	right_hip = _build_leg("Right", 1.0, pelvis)
	left_knee = left_hip.get_node("Knee") as Node3D
	right_knee = right_hip.get_node("Knee") as Node3D


func _build_arm(side: String, direction: float, parent: Node3D) -> Node3D:
	var shoulder := _pivot(side + "Shoulder", parent, Vector3(direction * 0.25, 0.13, 0.0))
	_add_capsule(side + "UpperArm", shoulder, 0.105, 0.34, SUIT, Vector3(0.0, -0.17, 0.0))
	_add_sphere(side + "ShoulderPlate", shoulder, 0.12, ARMOR, Vector3.ZERO)

	var elbow := _pivot("Elbow", shoulder, Vector3(0.0, -0.34, 0.0))
	_add_capsule(side + "Forearm", elbow, 0.085, 0.31, SUIT, Vector3(0.0, -0.155, 0.0))
	var hand := _pivot("Hand", elbow, Vector3(0.0, -0.31, 0.0))
	_add_box(side + "WristGuard", hand, Vector3(0.16, 0.09, 0.14), ARMOR, Vector3(0.0, -0.025, 0.0))
	_add_sphere(side + "Glove", hand, 0.075, DARK, Vector3(0.0, -0.11, -0.005))
	return shoulder


func _build_leg(side: String, direction: float, parent: Node3D) -> Node3D:
	var hip := _pivot(side + "Hip", parent, Vector3(direction * 0.13, -0.06, 0.0))
	_add_capsule(side + "Thigh", hip, 0.13, 0.44, SUIT, Vector3(0.0, -0.20, 0.0))

	var knee := _pivot("Knee", hip, Vector3(0.0, -0.40, 0.0))
	_add_box(side + "KneePad", knee, Vector3(0.22, 0.16, 0.13), ARMOR, Vector3(0.0, -0.015, -0.035))
	_add_capsule(side + "Shin", knee, 0.105, 0.42, SUIT, Vector3(0.0, -0.20, 0.0))

	var ankle := _pivot("Ankle", knee, Vector3(0.0, -0.40, 0.0))
	_add_box(side + "Boot", ankle, Vector3(0.20, 0.14, 0.32), DARK, Vector3(0.0, -0.055, -0.075))
	_add_box(side + "BootLight", ankle, Vector3(0.10, 0.025, 0.018), ORANGE, Vector3(0.0, -0.035, -0.235))
	return hip


func _pivot(node_name: String, parent: Node3D, offset: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = offset
	parent.add_child(pivot)
	return pivot


func _material(color: Color, metallic: float = 0.25, roughness: float = 0.55) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if color == CYAN or color == ORANGE:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.65
	return material


func _add_box(part_name: String, parent: Node3D, size: Vector3, color: Color, offset: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.material_override = _material(color)
	part.position = offset
	parent.add_child(part)


func _add_sphere(part_name: String, parent: Node3D, radius: float, color: Color, offset: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	part.mesh = mesh
	part.material_override = _material(color, 0.48, 0.3)
	part.position = offset
	parent.add_child(part)


func _add_capsule(part_name: String, parent: Node3D, radius: float, height: float, color: Color, offset: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 6
	part.mesh = mesh
	part.material_override = _material(color)
	part.position = offset
	parent.add_child(part)


func _apply_gait() -> void:
	var stride := sin(gait_time) * 0.48 * gait_weight
	var knee_bend := maxf(0.0, cos(gait_time)) * 0.58 * gait_weight
	var arm_swing := sin(gait_time) * 0.34 * gait_weight
	var idle_breath := sin(gait_time * 0.5) * 0.018

	left_hip.rotation.x = stride
	right_hip.rotation.x = -stride
	left_knee.rotation.x = knee_bend
	right_knee.rotation.x = maxf(0.0, -cos(gait_time)) * 0.58 * gait_weight
	left_shoulder.rotation.x = -arm_swing
	right_shoulder.rotation.x = arm_swing
	left_elbow.rotation.x = -0.12 * gait_weight
	right_elbow.rotation.x = -0.12 * gait_weight
	spine.rotation.x = idle_breath - absf(stride) * 0.035
	chest.rotation.x = -idle_breath * 0.5
	head.rotation.x = -idle_breath * 0.2
