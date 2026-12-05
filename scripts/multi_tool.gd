extends Node3D
class_name SpaceRepairMultiTool

## Lightweight first-person engineering multi-tool.
## The tool is shown only after the player collects the repair toolkit.

var rest_position: Vector3
var active_tween: Tween
var tip_material: StandardMaterial3D


func _ready() -> void:
	rest_position = position
	_build_model()


func _build_model() -> void:
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color("#263746")
	body_material.metallic = 0.62
	body_material.roughness = 0.34

	var grip_material := StandardMaterial3D.new()
	grip_material.albedo_color = Color("#101B24")
	grip_material.roughness = 0.82

	var metal_material := StandardMaterial3D.new()
	metal_material.albedo_color = Color("#A8B8C2")
	metal_material.metallic = 0.78
	metal_material.roughness = 0.28

	tip_material = StandardMaterial3D.new()
	tip_material.albedo_color = Color("#FF9B35")
	tip_material.emission_enabled = true
	tip_material.emission = Color("#FF7A24")
	tip_material.emission_energy_multiplier = 0.65

	_add_box("MainGrip", Vector3(0.105, 0.17, 0.22), Vector3(0.0, 0.0, 0.045), grip_material)
	_add_box("GripArmor", Vector3(0.12, 0.075, 0.13), Vector3(0.0, 0.015, 0.045), body_material)
	_add_box("UpperHousing", Vector3(0.085, 0.085, 0.24), Vector3(0.0, 0.075, -0.145), body_material)
	_add_box("TopRail", Vector3(0.045, 0.025, 0.19), Vector3(0.0, 0.13, -0.13), metal_material)
	_add_box("ToolCollar", Vector3(0.105, 0.105, 0.055), Vector3(0.0, 0.075, -0.275), metal_material)
	_add_box("EmitterHousing", Vector3(0.075, 0.075, 0.09), Vector3(0.0, 0.075, -0.335), grip_material)
	_add_box("Emitter", Vector3(0.045, 0.045, 0.018), Vector3(0.0, 0.075, -0.39), tip_material)
	_add_box("StatusIndicator", Vector3(0.025, 0.018, 0.012), Vector3(0.0, 0.125, -0.055), tip_material)
	_add_box("SidePanel", Vector3(0.012, 0.055, 0.12), Vector3(0.052, 0.015, -0.13), metal_material)
	_add_box("SideGrip", Vector3(0.014, 0.09, 0.12), Vector3(-0.056, -0.015, 0.045), body_material)


func _add_box(node_name: String, box_size: Vector3, box_position: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = box_size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.position = box_position
	add_child(mesh_instance)


func activate() -> void:
	if active_tween and active_tween.is_running():
		active_tween.kill()

	active_tween = create_tween()
	active_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	active_tween.tween_property(self, "position", rest_position + Vector3(0.0, -0.025, -0.13), 0.10)
	active_tween.tween_property(self, "position", rest_position, 0.18)

	if is_instance_valid(tip_material):
		tip_material.emission_energy_multiplier = 2.2
		active_tween.tween_property(tip_material, "emission_energy_multiplier", 0.65, 0.28)
