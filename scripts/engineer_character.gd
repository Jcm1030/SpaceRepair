extends Node3D
class_name EngineerCharacter

# Procedural AURORA-7 engineer with animated pivot groups.
# Geometry is generated at runtime from low-poly primitives; no external assets.

var suit_material: StandardMaterial3D
var armor_material: StandardMaterial3D
var dark_material: StandardMaterial3D
var visor_material: StandardMaterial3D
var accent_material: StandardMaterial3D
var glove_material: StandardMaterial3D
var fabric_light: StandardMaterial3D
var torso_pivot: Node3D
var head_pivot: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var animation_time: float = 0.0


func _ready() -> void:
	_create_materials()
	_build_body()


func _process(delta: float) -> void:
	animation_time += delta
	var movement_speed := 0.0
	var moving := false
	var body := get_parent() as CharacterBody3D
	if body != null:
		movement_speed = Vector2(body.velocity.x, body.velocity.z).length()
		moving = movement_speed > 0.18

	var gait_rate := clampf(movement_speed / 4.0, 0.0, 1.4)
	var gait := sin(animation_time * 8.5) * gait_rate
	var idle_breath := sin(animation_time * 1.8) * 0.012

	if is_instance_valid(torso_pivot):
		torso_pivot.position.y = 1.08 + idle_breath + (absf(gait) * 0.018)
		torso_pivot.rotation.z = sin(animation_time * 4.25) * 0.018 * gait_rate
	if is_instance_valid(head_pivot):
		head_pivot.rotation.y = sin(animation_time * 0.65) * 0.035
		head_pivot.rotation.x = sin(animation_time * 0.9) * 0.018
	if is_instance_valid(left_arm_pivot):
		left_arm_pivot.rotation.x = -gait * 0.62
		left_arm_pivot.rotation.z = -0.045 - gait * 0.08
	if is_instance_valid(right_arm_pivot):
		right_arm_pivot.rotation.x = gait * 0.62
		right_arm_pivot.rotation.z = 0.045 + gait * 0.08
	if is_instance_valid(left_leg_pivot):
		left_leg_pivot.rotation.x = gait * 0.72
	if is_instance_valid(right_leg_pivot):
		right_leg_pivot.rotation.x = -gait * 0.72

	if not moving:
		var idle := sin(animation_time * 1.6)
		if is_instance_valid(left_arm_pivot):
			left_arm_pivot.rotation.x = idle * 0.018
		if is_instance_valid(right_arm_pivot):
			right_arm_pivot.rotation.x = -idle * 0.018


func _create_materials() -> void:
	suit_material = _material(Color("#263746"), 0.18, 0.72)
	armor_material = _material(Color("#A8B8C2"), 0.62, 0.34)
	dark_material = _material(Color("#101820"), 0.28, 0.55)
	visor_material = _material(Color("#082B3A"), 0.72, 0.16, Color("#087A9C"), 0.55)
	accent_material = _material(Color("#E18A32"), 0.35, 0.48, Color("#FF8A24"), 0.45)
	glove_material = _material(Color("#18232B"), 0.08, 0.78)
	fabric_light = _material(Color("#506574"), 0.12, 0.82)


func _material(color: Color, metallic: float, roughness: float, glow: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if energy > 0.0:
		material.emission_enabled = true
		material.emission = glow
		material.emission_energy_multiplier = energy
	return material


func _add_box(parent: Node3D, node_name: String, size: Vector3, position: Vector3, material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation = rotation
	parent.add_child(instance)
	return instance


func _add_capsule(parent: Node3D, node_name: String, radius: float, height: float, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 5
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	return instance


func _add_sphere(parent: Node3D, node_name: String, radius: float, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 14
	mesh.rings = 8
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	return instance


func _pivot(node_name: String, position: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = position
	add_child(pivot)
	return pivot


func _build_body() -> void:
	# Main torso group: layered pressure suit, chest plate, harness and controls.
	torso_pivot = _pivot("TorsoPivot", Vector3(0.0, 1.08, 0.0))
	_add_capsule(torso_pivot, "PressureSuitTorso", 0.255, 0.76, Vector3(0.0, 0.02, 0.0), suit_material)
	_add_box(torso_pivot, "ChestArmor", Vector3(0.47, 0.36, 0.13), Vector3(0.0, 0.16, -0.205), armor_material)
	_add_box(torso_pivot, "ChestArmorInset", Vector3(0.31, 0.19, 0.025), Vector3(0.0, 0.16, -0.279), dark_material)
	_add_box(torso_pivot, "ChestIDPlate", Vector3(0.19, 0.075, 0.022), Vector3(0.0, 0.245, -0.294), armor_material)
	_add_box(torso_pivot, "ChestStatusLight", Vector3(0.055, 0.026, 0.014), Vector3(0.0, 0.245, -0.309), accent_material)
	_add_box(torso_pivot, "LeftChestRib", Vector3(0.055, 0.22, 0.035), Vector3(-0.19, 0.12, -0.265), fabric_light)
	_add_box(torso_pivot, "RightChestRib", Vector3(0.055, 0.22, 0.035), Vector3(0.19, 0.12, -0.265), fabric_light)
	_add_box(torso_pivot, "UtilityHarness", Vector3(0.53, 0.085, 0.31), Vector3(0.0, -0.22, 0.0), dark_material)
	_add_box(torso_pivot, "Buckle", Vector3(0.13, 0.09, 0.035), Vector3(0.0, -0.22, -0.17), accent_material)
	_add_box(torso_pivot, "LifeSupportPack", Vector3(0.36, 0.52, 0.22), Vector3(0.0, 0.13, 0.235), dark_material)
	_add_box(torso_pivot, "PackTopArmor", Vector3(0.29, 0.12, 0.24), Vector3(0.0, 0.36, 0.24), armor_material)
	_add_box(torso_pivot, "PackStatusBar", Vector3(0.2, 0.045, 0.018), Vector3(0.0, 0.14, 0.35), accent_material)
	_add_box(torso_pivot, "LeftUtilityPouch", Vector3(0.13, 0.17, 0.12), Vector3(-0.29, -0.2, 0.0), dark_material)
	_add_box(torso_pivot, "RightUtilityPouch", Vector3(0.13, 0.17, 0.12), Vector3(0.29, -0.2, 0.0), dark_material)

	# Helmet with neck seal, layered rim, broad tinted face shield and markings.
	head_pivot = _pivot("HeadPivot", Vector3(0.0, 1.63, 0.0))
	_add_capsule(head_pivot, "NeckSeal", 0.115, 0.18, Vector3(0.0, -0.12, 0.0), dark_material)
	_add_sphere(head_pivot, "HelmetShell", 0.215, Vector3(0.0, 0.04, 0.0), armor_material)
	_add_box(head_pivot, "HelmetVisor", Vector3(0.315, 0.15, 0.052), Vector3(0.0, 0.045, -0.18), visor_material)
	_add_box(head_pivot, "VisorTopRim", Vector3(0.33, 0.035, 0.06), Vector3(0.0, 0.14, -0.17), dark_material)
	_add_box(head_pivot, "VisorBottomRim", Vector3(0.33, 0.035, 0.06), Vector3(0.0, -0.05, -0.17), dark_material)
	_add_box(head_pivot, "HelmetStripe", Vector3(0.045, 0.115, 0.018), Vector3(0.0, 0.045, -0.211), accent_material)
	_add_sphere(head_pivot, "LeftHelmetComms", 0.065, Vector3(-0.205, 0.025, 0.0), dark_material)
	_add_sphere(head_pivot, "RightHelmetComms", 0.065, Vector3(0.205, 0.025, 0.0), dark_material)
	_add_box(head_pivot, "LeftCommsLight", Vector3(0.018, 0.06, 0.045), Vector3(-0.252, 0.03, -0.01), accent_material)

	# Shoulder pads and arm pivots. Arms swing independently at the shoulders.
	_add_sphere(self, "LeftShoulderArmor", 0.15, Vector3(-0.3, 1.38, 0.0), armor_material)
	_add_sphere(self, "RightShoulderArmor", 0.15, Vector3(0.3, 1.38, 0.0), armor_material)
	left_arm_pivot = _pivot("LeftArmPivot", Vector3(-0.32, 1.34, 0.0))
	right_arm_pivot = _pivot("RightArmPivot", Vector3(0.32, 1.34, 0.0))
	_build_arm(left_arm_pivot, -1.0)
	_build_arm(right_arm_pivot, 1.0)

	# Hip, thigh and boot groups with a simple alternating walk cycle.
	_add_box(self, "HipArmor", Vector3(0.47, 0.2, 0.29), Vector3(0.0, 0.76, 0.0), dark_material)
	left_leg_pivot = _pivot("LeftLegPivot", Vector3(-0.145, 0.73, 0.0))
	right_leg_pivot = _pivot("RightLegPivot", Vector3(0.145, 0.73, 0.0))
	_build_leg(left_leg_pivot, -1.0)
	_build_leg(right_leg_pivot, 1.0)


func _build_arm(pivot: Node3D, side: float) -> void:
	_add_capsule(pivot, "UpperArmFabric", 0.112, 0.43, Vector3(0.0, -0.24, 0.0), suit_material)
	_add_box(pivot, "UpperArmArmor", Vector3(0.19, 0.22, 0.15), Vector3(0.0, -0.18, -0.015), armor_material)
	_add_box(pivot, "ShoulderStripe", Vector3(0.13, 0.045, 0.16), Vector3(0.0, -0.045, -0.015), accent_material)
	_add_capsule(pivot, "ForearmFabric", 0.09, 0.37, Vector3(0.0, -0.59, -0.015), fabric_light)
	_add_box(pivot, "ForearmGuard", Vector3(0.17, 0.22, 0.12), Vector3(0.0, -0.57, -0.075), dark_material)
	_add_box(pivot, "WristCuff", Vector3(0.19, 0.075, 0.15), Vector3(0.0, -0.79, -0.035), armor_material)
	_add_sphere(pivot, "GlovePalm", 0.092, Vector3(0.0, -0.91, -0.055), glove_material)
	for finger in range(4):
		var finger_x := (float(finger) - 1.5) * 0.037
		_add_capsule(pivot, "GloveFinger_%d" % finger, 0.018, 0.085, Vector3(finger_x, -0.99, -0.095), glove_material)
	_add_capsule(pivot, "GloveThumb", 0.022, 0.09, Vector3(-side * 0.09, -0.92, -0.06), glove_material)
	_add_box(pivot, "WristStatus", Vector3(0.07, 0.025, 0.012), Vector3(0.0, -0.79, -0.113), accent_material)


func _build_leg(pivot: Node3D, side: float) -> void:
	_add_capsule(pivot, "ThighFabric", 0.13, 0.48, Vector3(0.0, -0.27, 0.0), suit_material)
	_add_box(pivot, "ThighArmor", Vector3(0.2, 0.22, 0.13), Vector3(0.0, -0.22, -0.09), armor_material)
	_add_box(pivot, "KneeGuard", Vector3(0.21, 0.15, 0.15), Vector3(0.0, -0.49, -0.08), dark_material)
	_add_capsule(pivot, "ShinFabric", 0.105, 0.38, Vector3(0.0, -0.68, 0.0), fabric_light)
	_add_box(pivot, "ShinPlate", Vector3(0.15, 0.23, 0.09), Vector3(0.0, -0.68, -0.09), armor_material)
	_add_box(pivot, "Boot", Vector3(0.25, 0.16, 0.36), Vector3(0.0, -0.91, -0.065), dark_material)
	_add_box(pivot, "BootToeArmor", Vector3(0.21, 0.08, 0.13), Vector3(0.0, -0.89, -0.22), armor_material)
	_add_box(pivot, "BootSole", Vector3(0.26, 0.035, 0.37), Vector3(0.0, -0.99, -0.055), accent_material)
