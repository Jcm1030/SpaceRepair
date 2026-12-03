extends CharacterBody3D

@export var move_speed: float = 4.0
@export var acceleration: float = 14.0
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.006
@export var interaction_distance: float = 3.2
@export_range(1, 100, 1) var repair_step: int = 25

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

var mobile_controls: Control
var camera_pitch: float = -0.16
var current_target: StaticBody3D
var inventory: Array[String] = []
var prompt_label: Label
var prompt_panel: PanelContainer
var interact_button: Button
var status_label: Label
var pov_button: Button


func _ready() -> void:
	mobile_controls = get_tree().current_scene.get_node_or_null("MobileControls")
	var settings := ConfigFile.new()
	if settings.load("user://space_repair.cfg") == OK:
		look_sensitivity = float(settings.get_value("settings", "look_sensitivity", look_sensitivity))
	camera_pivot.rotation.x = camera_pitch
	_build_interaction_ui()
	_update_hud()


func _physics_process(delta: float) -> void:
	var move_input := Vector2.ZERO
	var look_delta := Vector2.ZERO

	if mobile_controls and mobile_controls.has_method("get_move_vector"):
		move_input = mobile_controls.get_move_vector()
		# Convert the joystick's positive-up value to Input.get_vector() convention.
		move_input.y = -move_input.y
		look_delta = mobile_controls.consume_look_delta()
	else:
		move_input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	camera_pivot.rotation.y -= look_delta.x * look_sensitivity
	camera_pitch = clampf(camera_pitch + look_delta.y * look_sensitivity, -0.75, 0.25)
	camera_pivot.rotation.x = camera_pitch

	# Use the actual camera orientation. The SpringArm is rotated 180 degrees
	# to place the camera behind the player, so CameraPivot's basis is not
	# the same as the direction the camera is actually viewing.
	var camera_basis := camera.global_transform.basis
	var camera_forward := Vector3(-camera_basis.z.x, 0.0, -camera_basis.z.z).normalized()
	var camera_right := Vector3(camera_basis.x.x, 0.0, camera_basis.x.z).normalized()

	# Input.get_vector() returns negative Y for forward.
	var direction := camera_right * move_input.x + camera_forward * -move_input.y

	# Keep analog strength and prevent diagonal movement from being faster.
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	var target_velocity := direction * move_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	_update_interaction_target()


func _build_interaction_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "InteractionUI"
	add_child(layer)

	prompt_panel = PanelContainer.new()
	prompt_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	prompt_panel.position = Vector2(-190.0, 28.0)
	prompt_panel.custom_minimum_size = Vector2(380.0, 96.0)
	prompt_panel.visible = false
	layer.add_child(prompt_panel)

	prompt_label = Label.new()
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_panel.add_child(prompt_label)

	interact_button = Button.new()
	interact_button.text = "INTERACT"
	interact_button.custom_minimum_size = Vector2(160.0, 64.0)
	interact_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact_button.position = Vector2(-190.0, -125.0)
	interact_button.add_theme_font_size_override("font_size", 20)
	interact_button.visible = false
	interact_button.pressed.connect(_interact)
	layer.add_child(interact_button)

	status_label = Label.new()
	status_label.position = Vector2(24.0, 22.0)
	status_label.add_theme_font_size_override("font_size", 18)
	layer.add_child(status_label)

	pov_button = Button.new()
	pov_button.text = "POV: THIRD"
	pov_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pov_button.position = Vector2(-172.0, 22.0)
	pov_button.custom_minimum_size = Vector2(150.0, 54.0)
	pov_button.add_theme_font_size_override("font_size", 16)
	pov_button.pressed.connect(_toggle_pov)
	layer.add_child(pov_button)


func _toggle_pov() -> void:
	if not camera_pivot.has_method("toggle_pov"):
		return
	var first_person: bool = camera_pivot.toggle_pov()
	pov_button.text = "POV: FIRST" if first_person else "POV: THIRD"


func _update_interaction_target() -> void:
	var start := camera.global_position
	var finish := start + (-camera.global_transform.basis.z * interaction_distance)
	var query := PhysicsRayQueryParameters3D.create(start, finish)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	current_target = null
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider is StaticBody3D and collider.is_in_group("interactable"):
			current_target = collider as StaticBody3D

	var visible_target := is_instance_valid(current_target)
	prompt_panel.visible = visible_target
	interact_button.visible = visible_target
	if visible_target:
		var title := str(current_target.get_meta("interaction_title", "OBJECT"))
		var description := str(current_target.get_meta("interaction_description", ""))
		if str(current_target.get_meta("interaction_kind", "")) == "station":
			var progress := int(current_target.get_meta("repair_progress", 0))
			description += "\nIntegrity restored: %d%%" % progress
			interact_button.text = "REPAIR" if progress < 100 else "RESTORED"
			interact_button.disabled = progress >= 100
		else:
			interact_button.text = "INTERACT"
			interact_button.disabled = false
		prompt_label.text = "%s\n%s" % [title, description]


func _interact() -> void:
	if not is_instance_valid(current_target):
		return

	var kind := str(current_target.get_meta("interaction_kind", ""))
	if kind == "tool":
		if not inventory.has("Repair Toolkit"):
			inventory.append("Repair Toolkit")
			current_target.set_meta("interaction_description", "Toolkit collected.")
			prompt_label.text = "REPAIR TOOLKIT ACQUIRED\nFind a damaged system and begin repairs."
			_update_hud()
		else:
			prompt_label.text = "TOOLKIT ALREADY COLLECTED"
	elif kind == "station":
		if not inventory.has("Repair Toolkit"):
			prompt_label.text = "REPAIR TOOLKIT REQUIRED\nSearch the engineering deck for the tool cabinet."
			return

		var progress := int(current_target.get_meta("repair_progress", 0))
		if progress >= 100:
			prompt_label.text = "SYSTEM RESTORED\nThis station is fully operational."
			return

		var station_step := int(current_target.get_meta("repair_step", repair_step))
		progress = mini(progress + maxi(station_step, 1), 100)
		current_target.set_meta("repair_progress", progress)
		var station := str(current_target.get_meta("interaction_title", "SYSTEM"))
		if progress >= 100:
			current_target.set_meta("interaction_description", "System restored and operational.")
			prompt_label.text = "%s RESTORED\nRepair complete. Move to the next system." % station
		else:
			prompt_label.text = "REPAIRING: %s\nSystem integrity: %d%%" % [station, progress]
		_update_hud()
		_update_interaction_target()


func _update_hud() -> void:
	var repaired_systems := 0
	var total_systems := 0
	for station in get_tree().get_nodes_in_group("repair_station"):
		total_systems += 1
		if int(station.get_meta("repair_progress", 0)) >= 100:
			repaired_systems += 1
	var tool_count := 1 if inventory.has("Repair Toolkit") else 0
	status_label.text = "SYSTEMS: %d/%d  |  TOOLS: %d" % [
		repaired_systems,
		total_systems,
		tool_count
	]
	if total_systems > 0 and repaired_systems == total_systems:
		status_label.text += "  |  DECK SECURED"
