extends Node3D
class_name SpaceEngineersCharacter

## Procedural AURORA-7 engineer with a real Skeleton3D hierarchy and runtime gait.
## All proportions use Godot metres and Y-up coordinates.

const SUIT := Color("#334D63")
const ARMOR := Color("#B7C7D1")
const DARK := Color("#18232B")
const VISOR := Color("#061D2B")
const ORANGE := Color("#F28C28")
const CYAN := Color("#28D7E8")

var skeleton: Skeleton3D
var gait_time: float = 0.0
var gait_weight: float = 0.0
var is_walking: bool = false


func _ready() -> void:
	_build_character_rig()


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


func _build_character_rig() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "AURORA7_Skeleton"
	add_child(skeleton)

	_add_bone("Root", -1, Vector3.ZERO)
	_add_bone("Pelvis", 0, Vector3(0.0, 0.91, 0.0))
	_add_bone("Spine", 1, Vector3(0.0, 0.20, 0.0))
	_add_bone("Chest", 2, Vector3(0.0, 0.25, 0.0))
	_add_bone("Neck", 3, Vector3(0.0, 0.27, 0.0))
	_add_bone("Head", 4, Vector3(0.0, 0.13, 0.0))
	_add_bone("LeftShoulder", 3, Vector3(-0.25, 0.13, 0.0))
	_add_bone("LeftElbow", 6, Vector3(-0.02, -0.29, 0.0))
	_add_bone("LeftHand", 7, Vector3(0.0, -0.25, 0.0))
	_add_bone("RightShoulder", 3, Vector3(0.25, 0.13, 0.0))
	_add_bone("RightElbow", 9, Vector3(0.02, -0.29, 0.0))
	_add_bone("RightHand", 10, Vector3(0.0, -0.25, 0.0))
	_add_bone("LeftHip", 1, Vector3(-0.13, -0.06, 0.0))
	_add_bone("LeftKnee", 12, Vector3(0.0, -0.40, 0.0))
	_add_bone("LeftAnkle", 13, Vector3(0.0, -0.39, 0.0))
	_add_bone("RightHip", 1, Vector3(0.13, -0.06, 0.0))
	_add_bone("RightKnee", 15, Vector3(0.0, -0.40, 0.0))
	_add_bone("RightAnkle", 16, Vector3(0.0, -0.39, 0.0))

	_add_box("ChestArmor", "Chest", Vector3(0.43, 0.43, 0.25), ARMOR, Vector3(0.0, 0.015, 0.0))
	_add_box("TorsoSuit", "Spine", Vector3(0.39, 0.39, 0.23), SUIT, Vector3(0.0, -0.015, 0.0))
	_add_box("PelvisArmor", "Pelvis", Vector3(0.39, 0.23, 0.25), SUIT, Vector3(0.0, -0.015, 0.0))
	_add_sphere("Helmet", "Head", 0.145, ARMOR, Vector3(0.0, 0.015, 0.0))
	_add_sphere("DarkVisor", "Head", 0.112, VISOR, Vector3(0.0, 0.025, -0.092))
	_add_box("ChestID", "Chest", Vector3(0.075, 0.045, 0.018), ORANGE, Vector3(0.13, 0.08, -0.135))
	_add_box("ChestStatus", "Chest", Vector3(0.045, 0.018, 0.018), CYAN, Vector3(-0.12, 0.08, -0.137))

	for side in ["Left", "Right"]:
		var sign := -1.0 if side == "Left" else 1.0
		_add_capsule(side + "UpperArm", side + "Shoulder", 0.105, 0.34, SUIT, Vector3(0.0, -0.17, 0.0))
		_add_sphere(side + "ShoulderPlate", side + "Shoulder", 0.12, ARMOR, Vector3(0.0, -0.015, 0.0))
		_add_capsule(side + "Forearm", side + "Elbow", 0.085, 0.31, SUIT, Vector3(0.0, -0.155, 0.0))
		_add_box(side + "WristGuard", side + "Hand", Vector3(0.16, 0.09, 0.14), ARMOR, Vector3(0.0, -0.025, 0.0))
		_add_sphere(side + "Glove", side + "Hand", 0.075, DARK, Vector3(0.0, -0.11, -0.005))
		_add_capsule(side + "Thigh", side + "Hip", 0.13, 0.44, SUIT, Vector3(0.0, -0.20, 0.0))
		_add_box(side + "KneePad", side + "Knee", Vector3(0.22, 0.16, 0.13), ARMOR, Vector3(0.0, -0.015, -0.035))
		_add_capsule(side + "Shin", side + "Knee", 0.105, 0.42, SUIT, Vector3(0.0, -0.20, 0.0))
		_add_box(side + "Boot", side + "Ankle", Vector3(0.20, 0.14, 0.32), DARK, Vector3(0.0, -0.055, -0.075))
		_add_box(side + "BootLight", side + "Ankle", Vector3(0.10, 0.025, 0.018), ORANGE, Vector3(0.0, -0.035, -0.235))

	_add_capsule("NeckSeal", "Neck", 0.075, 0.14, DARK, Vector3(0.0, -0.035, 0.0))


func _add_bone(bone_name: String, parent_index: int, rest_position: Vector3) -> void:
	var index := skeleton.get_bone_count()
	skeleton.add_bone(bone_name)
	skeleton.set_bone_parent(index, parent_index)
	skeleton.set_bone_rest(index, Transform3D(Basis.IDENTITY, rest_position))


func _attachment(bone_name: String) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.name = bone_name + "Attachment"
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	return attachment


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


func _add_box(part_name: String, bone_name: String, size: Vector3, color: Color, offset: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.material_override = _material(color)
	part.position = offset
	_attachment(bone_name).add_child(part)


func _add_sphere(part_name: String, bone_name: String, radius: float, color: Color, offset: Vector3) -> void:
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
	_attachment(bone_name).add_child(part)


func _add_capsule(part_name: String, bone_name: String, radius: float, height: float, color: Color, offset: Vector3) -> void:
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
	_attachment(bone_name).add_child(part)


func _apply_gait() -> void:
	var stride := sin(gait_time) * 0.48 * gait_weight
	var knee_bend := maxf(0.0, cos(gait_time)) * 0.58 * gait_weight
	var arm_swing := sin(gait_time) * 0.34 * gait_weight
	var idle_breath := sin(gait_time * 0.5) * 0.018
	_set_bone_rotation("LeftHip", stride)
	_set_bone_rotation("RightHip", -stride)
	_set_bone_rotation("LeftKnee", knee_bend)
	_set_bone_rotation("RightKnee", maxf(0.0, -cos(gait_time)) * 0.58 * gait_weight)
	_set_bone_rotation("LeftShoulder", -arm_swing)
	_set_bone_rotation("RightShoulder", arm_swing)
	_set_bone_rotation("LeftElbow", -0.12 * gait_weight)
	_set_bone_rotation("RightElbow", -0.12 * gait_weight)
	_set_bone_rotation("Spine", idle_breath - absf(stride) * 0.035)
	_set_bone_rotation("Chest", -idle_breath * 0.5)
	_set_bone_rotation("Head", -idle_breath * 0.2)


func _set_bone_rotation(bone_name: String, angle: float) -> void:
	var bone_index := skeleton.find_bone(bone_name)
	if bone_index >= 0:
		skeleton.set_bone_pose_rotation(bone_index, Quaternion(Vector3.RIGHT, angle))
