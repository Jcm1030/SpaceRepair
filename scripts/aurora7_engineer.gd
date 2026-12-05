extends Node3D
class_name Aurora7Engineer

## Procedural motion for the articulated node hierarchy inside the AURORA-7 GLB.
## The source asset has separate meshes parented to body-part nodes, not a skinned rig.

var hips: Node3D
var spine: Node3D
var chest: Node3D
var head: Node3D
var left_upper_arm: Node3D
var right_upper_arm: Node3D
var left_lower_arm: Node3D
var right_lower_arm: Node3D
var left_upper_leg: Node3D
var right_upper_leg: Node3D
var left_lower_leg: Node3D
var right_lower_leg: Node3D

var rest_rotations: Dictionary = {}
var hips_rest_position: Vector3
var animation_time: float = 0.0


func _ready() -> void:
	var model_root := get_node_or_null("Model")
	if model_root == null:
		push_warning("AURORA-7 model instance is missing.")
		return

	hips = _find_part(model_root, "Hips")
	spine = _find_part(model_root, "Spine")
	chest = _find_part(model_root, "Chest")
	head = _find_part(model_root, "Head")
	left_upper_arm = _find_part(model_root, "UpperArm.L")
	right_upper_arm = _find_part(model_root, "UpperArm.R")
	left_lower_arm = _find_part(model_root, "LowerArm.L")
	right_lower_arm = _find_part(model_root, "LowerArm.R")
	left_upper_leg = _find_part(model_root, "UpperLeg.L")
	right_upper_leg = _find_part(model_root, "UpperLeg.R")
	left_lower_leg = _find_part(model_root, "LowerLeg.L")
	right_lower_leg = _find_part(model_root, "LowerLeg.R")

	for part in _all_parts():
		if is_instance_valid(part):
			rest_rotations[part] = part.rotation
	if is_instance_valid(hips):
		hips_rest_position = hips.position


func _find_part(root: Node, part_name: String) -> Node3D:
	var found := root.find_child(part_name, true, false)
	return found as Node3D


func _all_parts() -> Array[Node3D]:
	return [
		hips, spine, chest, head,
		left_upper_arm, right_upper_arm,
		left_lower_arm, right_lower_arm,
		left_upper_leg, right_upper_leg,
		left_lower_leg, right_lower_leg
	]


func _process(delta: float) -> void:
	if rest_rotations.is_empty():
		return

	var movement_speed := 0.0
	var parent_body := get_parent() as CharacterBody3D
	if is_instance_valid(parent_body):
		movement_speed = Vector2(parent_body.velocity.x, parent_body.velocity.z).length()

	var movement_blend := clampf(movement_speed / 3.5, 0.0, 1.0)
	animation_time += delta * lerpf(1.6, 7.0, movement_blend)
	var gait := sin(animation_time)
	var idle_sway := sin(animation_time * 0.5)

	_set_rotation(spine, Vector3(0.0, 0.0, idle_sway * 0.018))
	_set_rotation(chest, Vector3(sin(animation_time * 2.0) * 0.012, 0.0, 0.0))
	_set_rotation(head, Vector3(0.0, idle_sway * 0.035, 0.0))

	_set_rotation(left_upper_arm, Vector3(gait * 0.28 * movement_blend - 0.025, 0.0, -0.025))
	_set_rotation(right_upper_arm, Vector3(-gait * 0.28 * movement_blend - 0.025, 0.0, 0.025))
	_set_rotation(left_lower_arm, Vector3(maxf(0.0, -gait) * 0.22 * movement_blend, 0.0, 0.0))
	_set_rotation(right_lower_arm, Vector3(maxf(0.0, gait) * 0.22 * movement_blend, 0.0, 0.0))

	_set_rotation(left_upper_leg, Vector3(-gait * 0.34 * movement_blend, 0.0, 0.0))
	_set_rotation(right_upper_leg, Vector3(gait * 0.34 * movement_blend, 0.0, 0.0))
	_set_rotation(left_lower_leg, Vector3(maxf(0.0, gait) * 0.42 * movement_blend, 0.0, 0.0))
	_set_rotation(right_lower_leg, Vector3(maxf(0.0, -gait) * 0.42 * movement_blend, 0.0, 0.0))

	if is_instance_valid(hips):
		hips.position = hips_rest_position + Vector3.UP * sin(animation_time * 2.0) * (0.006 + movement_blend * 0.018)


func _set_rotation(part: Node3D, offset: Vector3) -> void:
	if not is_instance_valid(part) or not rest_rotations.has(part):
		return
	part.rotation = rest_rotations[part] + offset
