extends Node3D
class_name EngineerCharacter

# Lightweight procedural AURORA-7 engineer. No external meshes or textures.

var suit_material: StandardMaterial3D
var armor_material: StandardMaterial3D
var dark_material: StandardMaterial3D
var visor_material: StandardMaterial3D
var accent_material: StandardMaterial3D
var glove_material: StandardMaterial3D


func _ready() -> void:
	_create_materials()
	_build_body()


func _create_materials() -> void:
	suit_material = _material(Color("#263746"), 0.18, 0.72)
	armor_material = _material(Color("#A8B8C2"), 0.62, 0.34)
	dark_material = _material(Color("#101820"), 0.28, 0.55)
	visor_material = _material(Color("#082B3A"), 0.72, 0.16, Color("#087A9C"), 0.35)
	accent_material = _material(Color("#E18A32"), 0.35, 0.48)
	glove_material = _material(Color("#18232B"), 0.08, 0.78)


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


func _add_box(node_name: String, size: Vector3, position: Vector3, material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation = rotation
	add_child(instance)
	return instance


func _add_capsule(node_name: String, radius: float, height: float, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 4
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	add_child(instance)
	return instance


func _add_sphere(node_name: String, radius: float, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	add_child(instance)
	return instance


func _build_body() -> void:
	# Torso and life-support harness.
	_add_capsule("SuitTorso", 0.255, 0.72, Vector3(0.0, 1.13, 0.0), suit_material)
	_add_box("ChestArmor", Vector3(0.43, 0.34, 0.12), Vector3(0.0, 1.28, -0.205), armor_material)
	_add_box("ChestIDPlate", Vector3(0.18, 0.085, 0.025), Vector3(0.0, 1.37, -0.274), dark_material)
	_add_box("ChestStatusLight", Vector3(0.055, 0.025, 0.018), Vector3(0.0, 1.37, -0.292), accent_material)
	_add_box("UtilityHarness", Vector3(0.5, 0.07, 0.29), Vector3(0.0, 0.91, 0.0), dark_material)

	# Shoulder armor and articulated arms.
	_add_sphere("LeftShoulder", 0.145, Vector3(-0.29, 1.37, 0.0), armor_material)
	_add_sphere("RightShoulder", 0.145, Vector3(0.29, 1.37, 0.0), armor_material)
	_add_capsule("LeftUpperArm", 0.105, 0.48, Vector3(-0.34, 1.08, 0.0), suit_material)
	_add_capsule("RightUpperArm", 0.105, 0.48, Vector3(0.34, 1.08, 0.0), suit_material)
	_add_capsule("LeftGlove", 0.09, 0.22, Vector3(-0.35, 0.78, -0.015), glove_material)
	_add_capsule("RightGlove", 0.09, 0.22, Vector3(0.35, 0.78, -0.015), glove_material)

	# Helmet, dark faceplate, and orange identification stripe.
	_add_sphere("Helmet", 0.205, Vector3(0.0, 1.66, 0.0), armor_material)
	_add_box("HelmetVisor", Vector3(0.29, 0.145, 0.045), Vector3(0.0, 1.665, -0.176), visor_material)
	_add_box("HelmetStripe", Vector3(0.055, 0.12, 0.018), Vector3(0.0, 1.665, -0.202), accent_material)

	# Leg sections and reinforced boots.
	_add_capsule("LeftLeg", 0.125, 0.72, Vector3(-0.145, 0.43, 0.0), suit_material)
	_add_capsule("RightLeg", 0.125, 0.72, Vector3(0.145, 0.43, 0.0), suit_material)
	_add_box("LeftBoot", Vector3(0.25, 0.16, 0.36), Vector3(-0.145, 0.09, -0.055), dark_material)
	_add_box("RightBoot", Vector3(0.25, 0.16, 0.36), Vector3(0.145, 0.09, -0.055), dark_material)

	# Compact back-mounted life-support unit.
	_add_box("LifeSupportPack", Vector3(0.34, 0.48, 0.2), Vector3(0.0, 1.22, 0.22), dark_material)
	_add_box("PackStatusBar", Vector3(0.19, 0.045, 0.025), Vector3(0.0, 1.32, 0.33), accent_material)
