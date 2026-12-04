extends Node3D
class_name SpaceEngineersCharacter

## Applies Space Repair's AURORA-7 suit palette to the repository astronaut GLB.
## The source asset is Z-up and centimeter-scaled, so normalize it for Godot's Y-up meters.

@onready var model: Node3D = $Model


func _ready() -> void:
	model.rotation.x = -PI / 2.0
	model.scale = Vector3.ONE * 0.01
	_apply_suit_materials()


func _apply_suit_materials() -> void:
	var materials := {
		"Object_2": _make_material("AURORA7 Navy Suit", "#334D63", 0.32, 0.58),
		"Object_3": _make_material("AURORA7 Dark Cyan Visor", "#061D2B", 0.88, 0.14, "#087F9D", 0.28),
		"Object_4": _make_material("AURORA7 Orange Identification", "#F28C28", 0.35, 0.42, "#F28C28", 0.22),
		"Object_5": _make_material("AURORA7 Light Armor", "#B7C7D1", 0.62, 0.34),
		"Object_6": _make_material("AURORA7 Status Lights", "#28D7E8", 0.28, 0.24, "#28D7E8", 1.15)
	}
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if materials.has(mesh_instance.name):
			mesh_instance.material_override = materials[mesh_instance.name]


func _make_material(material_name: String, color_hex: String, metallic: float, roughness: float, glow_hex: String = "#000000", glow_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.resource_name = material_name
	material.albedo_color = Color(color_hex)
	material.metallic = metallic
	material.roughness = roughness
	if glow_energy > 0.0:
		material.emission_enabled = true
		material.emission = Color(glow_hex)
		material.emission_energy_multiplier = glow_energy
	return material
