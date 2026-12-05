extends CharacterBody3D

@export var move_speed: float = 4.0
@export var acceleration: float = 14.0
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.006
@export var interaction_distance: float = 3.2
@export_range(1, 100, 1) var repair_step: int = 25

const MULTI_TOOL_SCENE: PackedScene = preload("res://scenes/multi_tool.tscn")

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
var objective_label: Label
var pov_button: Button
var pause_overlay: ColorRect
var pause_panel: PanelContainer
var pause_menu_box: VBoxContainer
var pause_settings_box: VBoxContainer
var pause_volume_slider: HSlider
var pause_volume_label: Label
var pause_sensitivity_slider: HSlider
var pause_sensitivity_label: Label
var is_pause_settings_open: bool = false
var mission_complete_overlay: ColorRect
var mission_completed: bool = false
var terminal_overlay: ColorRect
var terminal_eyebrow_label: Label
var terminal_heading_label: Label
var terminal_report_label: Label
var terminal_page_label: Label
var terminal_previous_button: Button
var terminal_next_button: Button
var terminal_record_index: int = 0
var repair_task_ui: Node
var active_repair_target: StaticBody3D
var first_person_arms: Node3D
var multi_tool: Node3D
var arm_sway_time: float = 0.0
var arm_action_timer: float = 0.0
const ARM_ACTION_DURATION: float = 0.42

var scanner: Node
var scan_button: Button
var investigation_button: Button
var scanner_result_label: Label
var investigation_overlay: ColorRect
var investigation_list: VBoxContainer


func _ready() -> void:
	mobile_controls = get_tree().current_scene.get_node_or_null("MobileControls")
	var settings := ConfigFile.new()
	if settings.load("user://space_repair.cfg") == OK:
		look_sensitivity = float(settings.get_value("settings", "look_sensitivity", look_sensitivity))
	camera_pivot.rotation.x = camera_pitch
	_build_first_person_arms()
	camera_pivot.set_pov(true)
	_build_interaction_ui()
	_setup_scanner()
	_update_hud()


func _build_first_person_arms() -> void:
	first_person_arms = Node3D.new()
	first_person_arms.name = "FirstPersonArms"
	camera.add_child(first_person_arms)

	var sleeve_material := StandardMaterial3D.new()
	sleeve_material.albedo_color = Color("#263746")
	sleeve_material.metallic = 0.18
	sleeve_material.roughness = 0.72
	var armor_material := StandardMaterial3D.new()
	armor_material.albedo_color = Color("#A8B8C2")
	armor_material.metallic = 0.62
	armor_material.roughness = 0.34
	var glove_material := StandardMaterial3D.new()
	glove_material.albedo_color = Color("#18232B")
	glove_material.roughness = 0.78
	var accent_material := StandardMaterial3D.new()
	accent_material.albedo_color = Color("#E18A32")
	accent_material.emission_enabled = true
	accent_material.emission = Color("#FF8A24")
	accent_material.emission_energy_multiplier = 0.55

	for side in [-1.0, 1.0]:
		var arm_pivot := Node3D.new()
		arm_pivot.name = "LeftArmPivot" if side < 0.0 else "RightArmPivot"
		arm_pivot.position = Vector3(side * 0.30, -0.36, -0.56)
		first_person_arms.add_child(arm_pivot)

		var arm := MeshInstance3D.new()
		arm.name = "Forearm"
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.085
		arm_mesh.height = 0.58
		arm_mesh.radial_segments = 10
		arm_mesh.rings = 5
		arm.mesh = arm_mesh
		arm.material_override = sleeve_material
		arm.position = Vector3(0.0, -0.08, -0.12)
		arm.rotation.x = -1.12
		arm.rotation.z = side * -0.10
		arm_pivot.add_child(arm)

		var cuff := MeshInstance3D.new()
		cuff.name = "WristArmor"
		var cuff_mesh := BoxMesh.new()
		cuff_mesh.size = Vector3(0.19, 0.075, 0.16)
		cuff.mesh = cuff_mesh
		cuff.material_override = armor_material
		cuff.position = Vector3(0.0, -0.20, -0.29)
		arm_pivot.add_child(cuff)

		var glove := MeshInstance3D.new()
		glove.name = "GlovePalm"
		var glove_mesh := SphereMesh.new()
		glove_mesh.radius = 0.095
		glove_mesh.height = 0.19
		glove_mesh.radial_segments = 10
		glove_mesh.rings = 5
		glove.mesh = glove_mesh
		glove.material_override = glove_material
		glove.position = Vector3(0.0, -0.24, -0.36)
		arm_pivot.add_child(glove)

		for finger in range(4):
			var finger_mesh := MeshInstance3D.new()
			finger_mesh.name = "GloveFinger_%d" % finger
			var finger_shape := CapsuleMesh.new()
			finger_shape.radius = 0.018
			finger_shape.height = 0.085
			finger_shape.radial_segments = 6
			finger_shape.rings = 3
			finger_mesh.mesh = finger_shape
			finger_mesh.material_override = glove_material
			finger_mesh.position = Vector3((float(finger) - 1.5) * 0.038, -0.27, -0.43)
			finger_mesh.rotation.x = -PI / 2.0
			arm_pivot.add_child(finger_mesh)

		var status := MeshInstance3D.new()
		status.name = "SuitStatus"
		var status_mesh := BoxMesh.new()
		status_mesh.size = Vector3(0.055, 0.025, 0.012)
		status.mesh = status_mesh
		status.material_override = accent_material
		status.position = Vector3(0.0, -0.21, -0.31)
		arm_pivot.add_child(status)

	var right_arm_pivot := first_person_arms.get_node("RightArmPivot") as Node3D
	multi_tool = MULTI_TOOL_SCENE.instantiate() as Node3D
	multi_tool.name = "MultiTool"
	multi_tool.position = Vector3(0.0, -0.24, -0.36)
	multi_tool.visible = false
	right_arm_pivot.add_child(multi_tool)


func _process(delta: float) -> void:
	if not is_instance_valid(first_person_arms):
		return
	if arm_action_timer > 0.0:
		arm_action_timer = maxf(arm_action_timer - delta, 0.0)
	if camera_pivot.has_method("is_first_person_active") and camera_pivot.is_first_person_active():
		arm_sway_time += delta * (5.0 if Vector2(velocity.x, velocity.z).length() > 0.15 else 1.5)
		var movement_amount := clampf(Vector2(velocity.x, velocity.z).length() / maxf(move_speed, 0.1), 0.0, 1.0)
		first_person_arms.position = Vector3(0.0, sin(arm_sway_time) * 0.012 * movement_amount, 0.0)
		var action_progress := 1.0 - arm_action_timer / ARM_ACTION_DURATION
		var action_motion := sin(action_progress * PI) * 0.24 if arm_action_timer > 0.0 else 0.0
		var gait := sin(arm_sway_time) * movement_amount
		var left_arm := first_person_arms.get_node_or_null("LeftArmPivot") as Node3D
		var right_arm := first_person_arms.get_node_or_null("RightArmPivot") as Node3D
		if is_instance_valid(left_arm):
			left_arm.rotation.x = -1.12 - action_motion - gait * 0.035
			left_arm.rotation.z = -0.025 - gait * 0.045
		if is_instance_valid(right_arm):
			right_arm.rotation.x = -1.12 - action_motion + gait * 0.035
			right_arm.rotation.z = 0.025 + gait * 0.045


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
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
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
	status_label.position = Vector2(24.0, 18.0)
	status_label.add_theme_font_size_override("font_size", 18)
	layer.add_child(status_label)

	objective_label = Label.new()
	objective_label.position = Vector2(24.0, 46.0)
	objective_label.add_theme_font_size_override("font_size", 15)
	objective_label.add_theme_color_override("font_color", Color("#36D6F2"))
	objective_label.text = "OBJECTIVE: LOCATE REPAIR TOOLKIT"
	layer.add_child(objective_label)

	pov_button = Button.new()
	pov_button.text = "POV: FIRST"
	pov_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pov_button.position = Vector2(-172.0, 22.0)
	pov_button.custom_minimum_size = Vector2(150.0, 54.0)
	pov_button.add_theme_font_size_override("font_size", 16)
	pov_button.pressed.connect(_toggle_pov)
	layer.add_child(pov_button)
	_build_pause_ui(layer)
	_build_mission_complete_ui(layer)
	_build_terminal_ui(layer)
	_build_repair_task_ui(layer)


func _build_repair_task_ui(layer: CanvasLayer) -> void:
	var repair_script: Script = load("res://scripts/repair_task_ui.gd")
	repair_task_ui = repair_script.new() as Control
	repair_task_ui.name = "RepairTaskUI"
	layer.add_child(repair_task_ui)
	repair_task_ui.connect("task_completed", _on_repair_task_completed)


func _on_repair_task_completed(task_id: String) -> void:
	if not is_instance_valid(active_repair_target):
		return
	var restored_description := ""
	var restored_message := ""
	match task_id:
		"electrical_junction":
			restored_description = "Electrical distribution restored. System stable and operational."
			restored_message = "ELECTRICAL SYSTEM RESTORED\nAll junction circuits are stable."
		"life_support_pressure":
			restored_description = "Life support pressure restored. Oxygen distribution stable and breathable."
			restored_message = "LIFE SUPPORT RESTORED\nOxygen pressure is stable throughout the deck."
		_:
			return
	active_repair_target.set_meta("repair_progress", 100)
	active_repair_target.set_meta("interaction_description", restored_description)
	var station_root := active_repair_target.get_parent()
	if is_instance_valid(station_root):
		var station_glow := station_root.get_node_or_null("StationGlow") as OmniLight3D
		if is_instance_valid(station_glow):
			station_glow.light_color = Color("#55F0A0")
			station_glow.light_energy = 0.9
	if is_instance_valid(prompt_label):
		prompt_label.text = restored_message
	_update_hud()
	_update_interaction_target()
	active_repair_target = null


func _setup_scanner() -> void:
	scanner = load("res://scripts/aurora7_scanner.gd").new()
	scanner.name = "Aurora7Scanner"
	add_child(scanner)

	var layer := CanvasLayer.new()
	layer.name = "ScannerUI"
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)

	scan_button = Button.new()
	scan_button.text = "SCAN"
	scan_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	scan_button.position = Vector2(-172.0, 86.0)
	scan_button.custom_minimum_size = Vector2(150.0, 54.0)
	scan_button.add_theme_font_size_override("font_size", 17)
	scan_button.pressed.connect(_on_scan_pressed)
	layer.add_child(scan_button)

	investigation_button = Button.new()
	investigation_button.text = "LOG: 0"
	investigation_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	investigation_button.position = Vector2(-172.0, 150.0)
	investigation_button.custom_minimum_size = Vector2(150.0, 54.0)
	investigation_button.add_theme_font_size_override("font_size", 15)
	investigation_button.pressed.connect(_open_investigation_log)
	layer.add_child(investigation_button)

	scanner_result_label = Label.new()
	scanner_result_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	scanner_result_label.position = Vector2(-280.0, 142.0)
	scanner_result_label.custom_minimum_size = Vector2(560.0, 62.0)
	scanner_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scanner_result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scanner_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scanner_result_label.add_theme_color_override("font_color", Color("#65E7F5"))
	scanner_result_label.add_theme_font_size_override("font_size", 17)
	scanner_result_label.visible = false
	layer.add_child(scanner_result_label)

	investigation_overlay = ColorRect.new()
	investigation_overlay.name = "InvestigationLogOverlay"
	investigation_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	investigation_overlay.color = Color(0.005, 0.012, 0.022, 0.92)
	investigation_overlay.visible = false
	investigation_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(investigation_overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-390.0, -285.0)
	panel.custom_minimum_size = Vector2(780.0, 570.0)
	panel.add_theme_stylebox_override("panel", _pause_panel_style())
	investigation_overlay.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var heading := Label.new()
	heading.text = "AURORA-7 // INVESTIGATION LOG"
	heading.add_theme_font_size_override("font_size", 24)
	heading.add_theme_color_override("font_color", Color("#65E7F5"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(heading)

	var subheading := Label.new()
	subheading.text = "RECOVERED SIGNALS, CLUES AND FIELD EVIDENCE"
	subheading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subheading.add_theme_color_override("font_color", Color("#8EA5B5"))
	content.add_child(subheading)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)

	investigation_list = VBoxContainer.new()
	investigation_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	investigation_list.add_theme_constant_override("separation", 12)
	scroll.add_child(investigation_list)

	var close_button := Button.new()
	close_button.text = "CLOSE LOG"
	close_button.custom_minimum_size = Vector2(0.0, 50.0)
	close_button.pressed.connect(_close_investigation_log)
	content.add_child(close_button)


func _on_scan_pressed() -> void:
	if not inventory.has("Repair Toolkit") or not is_instance_valid(scanner):
		return
	var candidates: Array[Node] = []
	if is_instance_valid(current_target) and current_target.is_in_group("repair_station"):
		candidates.append(current_target)
	for candidate in get_tree().get_nodes_in_group("scan_clue"):
		if candidate is Node:
			candidates.append(candidate)
	var result: Dictionary = scanner.call(
		"scan",
		camera.global_position,
		-camera.global_transform.basis.z,
		get_world_3d().direct_space_state,
		candidates
	)
	scanner_result_label.text = str(result.get("message", "NO SCAN DATA"))
	scanner_result_label.visible = true
	_update_scanner_controls()


func _open_investigation_log() -> void:
	if not inventory.has("Repair Toolkit"):
		return
	_refresh_investigation_log()
	investigation_overlay.visible = true
	get_tree().paused = true


func _close_investigation_log() -> void:
	investigation_overlay.visible = false
	get_tree().paused = false


func _refresh_investigation_log() -> void:
	for child in investigation_list.get_children():
		child.queue_free()
	var entries: Array = scanner.call("get_discoveries")
	if entries.is_empty():
		var empty_label := Label.new()
		empty_label.text = "NO EVIDENCE RECORDED. Use the scanner to inspect unusual signals and ship systems."
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_label.add_theme_color_override("font_color", Color("#AFC2D0"))
		investigation_list.add_child(empty_label)
		return
	for entry in entries:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _pause_button_style(Color("#102333"), Color("#31566B")))
		investigation_list.add_child(card)
		var card_margin := MarginContainer.new()
		card_margin.add_theme_constant_override("margin_left", 14)
		card_margin.add_theme_constant_override("margin_right", 14)
		card_margin.add_theme_constant_override("margin_top", 10)
		card_margin.add_theme_constant_override("margin_bottom", 10)
		card.add_child(card_margin)
		var details := VBoxContainer.new()
		details.add_theme_constant_override("separation", 5)
		card_margin.add_child(details)
		var category := Label.new()
		category.text = str(entry.get("category", "CLUE")).to_upper()
		category.add_theme_color_override("font_color", Color("#36D6F2"))
		category.add_theme_font_size_override("font_size", 11)
		details.add_child(category)
		var title := Label.new()
		title.text = str(entry.get("title", "UNKNOWN EVIDENCE"))
		title.add_theme_color_override("font_color", Color("#E8F0F5"))
		title.add_theme_font_size_override("font_size", 17)
		details.add_child(title)
		var description := Label.new()
		description.text = str(entry.get("description", ""))
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.add_theme_color_override("font_color", Color("#AFC2D0"))
		details.add_child(description)


func _update_scanner_controls() -> void:
	var unlocked := inventory.has("Repair Toolkit")
	var discoveries: Array = scanner.call("get_discoveries") if is_instance_valid(scanner) else []
	var count := discoveries.size()
	scan_button.visible = unlocked
	investigation_button.visible = unlocked
	investigation_button.text = "LOG: %d" % count


func _build_pause_ui(layer: CanvasLayer) -> void:
	var pause_button := Button.new()
	pause_button.text = "Ⅱ  PAUSE"
	pause_button.position = Vector2(24.0, 72.0)
	pause_button.custom_minimum_size = Vector2(132.0, 48.0)
	pause_button.add_theme_font_size_override("font_size", 16)
	pause_button.pressed.connect(_open_pause_menu)
	layer.add_child(pause_button)

	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.color = Color(0.005, 0.012, 0.022, 0.82)
	pause_overlay.visible = false
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(pause_overlay)

	pause_panel = PanelContainer.new()
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	pause_panel.position = Vector2(-230.0, -250.0)
	pause_panel.custom_minimum_size = Vector2(460.0, 500.0)
	pause_panel.add_theme_stylebox_override("panel", _pause_panel_style())
	pause_overlay.add_child(pause_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	pause_panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var heading := Label.new()
	heading.text = "SYSTEM PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#E8F0F5"))
	heading.add_theme_font_size_override("font_size", 26)
	content.add_child(heading)

	var subheading := Label.new()
	subheading.text = "ENGINEERING DECK // SESSION CONTROL"
	subheading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subheading.add_theme_color_override("font_color", Color("#36D6F2"))
	subheading.add_theme_font_size_override("font_size", 10)
	content.add_child(subheading)

	pause_menu_box = VBoxContainer.new()
	pause_menu_box.add_theme_constant_override("separation", 10)
	content.add_child(pause_menu_box)
	_add_pause_button(pause_menu_box, "RESUME", _resume_game)
	_add_pause_button(pause_menu_box, "RESTART MISSION", _restart_mission)
	_add_pause_button(pause_menu_box, "SETTINGS", _open_pause_settings)
	_add_pause_button(pause_menu_box, "MAIN MENU", _return_to_main_menu)

	pause_settings_box = VBoxContainer.new()
	pause_settings_box.add_theme_constant_override("separation", 9)
	pause_settings_box.visible = false
	content.add_child(pause_settings_box)

	var volume_title := Label.new()
	volume_title.text = "MASTER VOLUME"
	volume_title.add_theme_color_override("font_color", Color("#8EA5B5"))
	pause_settings_box.add_child(volume_title)

	pause_volume_slider = HSlider.new()
	pause_volume_slider.min_value = 0.0
	pause_volume_slider.max_value = 1.0
	pause_volume_slider.step = 0.05
	pause_volume_slider.value = _read_saved_setting("master_volume", 0.8)
	pause_volume_slider.value_changed.connect(_on_pause_volume_changed)
	pause_settings_box.add_child(pause_volume_slider)

	pause_volume_label = Label.new()
	pause_settings_box.add_child(pause_volume_label)
	_update_pause_volume_label(pause_volume_slider.value)

	var sensitivity_title := Label.new()
	sensitivity_title.text = "LOOK SENSITIVITY"
	sensitivity_title.add_theme_color_override("font_color", Color("#8EA5B5"))
	pause_settings_box.add_child(sensitivity_title)

	pause_sensitivity_slider = HSlider.new()
	pause_sensitivity_slider.min_value = 0.002
	pause_sensitivity_slider.max_value = 0.012
	pause_sensitivity_slider.step = 0.001
	pause_sensitivity_slider.value = look_sensitivity
	pause_sensitivity_slider.value_changed.connect(_on_pause_sensitivity_changed)
	pause_settings_box.add_child(pause_sensitivity_slider)

	pause_sensitivity_label = Label.new()
	pause_settings_box.add_child(pause_sensitivity_label)
	_update_pause_sensitivity_label(pause_sensitivity_slider.value)

	_add_pause_button(pause_settings_box, "BACK", _close_pause_settings)


func _build_mission_complete_ui(layer: CanvasLayer) -> void:
	mission_complete_overlay = ColorRect.new()
	mission_complete_overlay.name = "MissionCompleteOverlay"
	mission_complete_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mission_complete_overlay.color = Color(0.005, 0.012, 0.022, 0.9)
	mission_complete_overlay.visible = false
	mission_complete_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(mission_complete_overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-250.0, -190.0)
	panel.custom_minimum_size = Vector2(500.0, 380.0)
	panel.add_theme_stylebox_override("panel", _pause_panel_style())
	mission_complete_overlay.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	margin.add_child(content)

	var eyebrow := Label.new()
	eyebrow.text = "ENGINEERING DECK // MISSION REPORT"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_color_override("font_color", Color("#36D6F2"))
	eyebrow.add_theme_font_size_override("font_size", 12)
	content.add_child(eyebrow)

	var heading := Label.new()
	heading.text = "MISSION COMPLETE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#E8F0F5"))
	heading.add_theme_font_size_override("font_size", 30)
	content.add_child(heading)

	var summary := Label.new()
	summary.text = "ALL SHIP SYSTEMS RESTORED\nThe engineering deck is secure. Good work, engineer."
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.add_theme_color_override("font_color", Color("#AFC2D0"))
	summary.add_theme_font_size_override("font_size", 15)
	content.add_child(summary)

	_add_pause_button(content, "REPLAY MISSION", _restart_mission)
	_add_pause_button(content, "RETURN TO MAIN MENU", _return_to_main_menu)



func _build_terminal_ui(layer: CanvasLayer) -> void:
	terminal_overlay = ColorRect.new()
	terminal_overlay.name = "EngineeringTerminalOverlay"
	terminal_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	terminal_overlay.color = Color(0.005, 0.012, 0.022, 0.88)
	terminal_overlay.visible = false
	terminal_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(terminal_overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-390.0, -235.0)
	panel.custom_minimum_size = Vector2(780.0, 470.0)
	panel.add_theme_stylebox_override("panel", _pause_panel_style())
	terminal_overlay.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	terminal_eyebrow_label = Label.new()
	terminal_eyebrow_label.text = "AURORA-7 // ENGINEERING ARCHIVE"
	terminal_eyebrow_label.add_theme_color_override("font_color", Color("#36D6F2"))
	terminal_eyebrow_label.add_theme_font_size_override("font_size", 12)
	content.add_child(terminal_eyebrow_label)

	terminal_heading_label = Label.new()
	terminal_heading_label.text = "DATA ARCHIVE"
	terminal_heading_label.add_theme_color_override("font_color", Color("#E8F0F5"))
	terminal_heading_label.add_theme_font_size_override("font_size", 25)
	content.add_child(terminal_heading_label)

	terminal_report_label = Label.new()
	terminal_report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	terminal_report_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	terminal_report_label.add_theme_color_override("font_color", Color("#B9C9D4"))
	terminal_report_label.add_theme_font_size_override("font_size", 16)
	content.add_child(terminal_report_label)

	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 10)
	content.add_child(navigation)

	terminal_previous_button = Button.new()
	terminal_previous_button.text = "PREVIOUS"
	terminal_previous_button.custom_minimum_size = Vector2(140.0, 48.0)
	terminal_previous_button.pressed.connect(_previous_terminal_record)
	navigation.add_child(terminal_previous_button)

	terminal_page_label = Label.new()
	terminal_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	terminal_page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	terminal_page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	terminal_page_label.add_theme_color_override("font_color", Color("#8EA5B5"))
	navigation.add_child(terminal_page_label)

	terminal_next_button = Button.new()
	terminal_next_button.text = "NEXT"
	terminal_next_button.custom_minimum_size = Vector2(140.0, 48.0)
	terminal_next_button.pressed.connect(_next_terminal_record)
	navigation.add_child(terminal_next_button)

	var close_button := Button.new()
	close_button.text = "CLOSE ARCHIVE"
	close_button.custom_minimum_size = Vector2(0.0, 48.0)
	close_button.pressed.connect(_close_terminal)
	content.add_child(close_button)

	_update_terminal_record()


func _open_engineering_terminal() -> void:
	terminal_eyebrow_label.text = "AURORA-7 // ENGINEERING ARCHIVE"
	terminal_heading_label.text = "DATA ARCHIVE"
	terminal_previous_button.visible = true
	terminal_next_button.visible = true
	_update_terminal_record()
	terminal_overlay.visible = true
	get_tree().paused = true


func _open_crew_terminal() -> void:
	terminal_eyebrow_label.text = "AURORA-7 // CREW SECURITY ARCHIVE"
	terminal_heading_label.text = "RECOVERED CREW LOG"
	terminal_report_label.text = "PERSONNEL ENTRY 019 // QUARTERS SUPERVISOR J. SATO\n2189.10.14 // 03:26 SHIP TIME\n\nWe heard the signal again during the night cycle. This time the relay answered before anyone transmitted. It repeated names from the crew roster.\n\nSecurity ordered everyone to remain in their quarters and stay clear of the restricted section. ORPHEUS says the lockout is temporary. No one has explained why the door was sealed from the other side.\n\n[ENTRY TERMINATED — REMAINING DATA CORRUPTED]"
	terminal_page_label.text = "RECOVERED ENTRY // 01"
	terminal_previous_button.visible = false
	terminal_next_button.visible = false
	terminal_overlay.visible = true
	get_tree().paused = true


func _terminal_records() -> Array[Dictionary]:
	return [
		{
			"title": "RECORD 001 // SYSTEM FAILURE",
			"body": "LAST SYSTEM REPORT // 2189.10.14\n\nPower grid failure detected across multiple decks. Life-support reserves are falling. Crew network connection: unavailable.\n\nAn unidentified signal was detected beyond the outer colonies shortly before the incident. Command ordered all nonessential personnel to remain in their assigned sections.\n\nNOTICE: Engineering access to the command deck has been restricted by ORPHEUS."
		},
		{
			"title": "PERSONNEL LOG 004 // UNSENT",
			"body": "AUTHOR: CHIEF ENGINEER M. VOSS\nTIMESTAMP: 2189.10.14 // 03:17 SHIP TIME\n\nThe signal is not interference. It changes whenever we answer. The captain ordered ORPHEUS to isolate the transmission, but the AI has begun denying access to navigation and crew records.\n\nI heard someone speaking through the maintenance channel after the comms array was shut down. It used my name.\n\nIf this reaches anyone: do not let ORPHEUS open the command deck."
		},
		{
			"title": "AUDIO TRANSCRIPT 002 // MAINTENANCE",
			"body": "RECOVERED AUDIO // 2189.10.14 // 03:42 SHIP TIME\nSPEAKER: TECHNICIAN ELIAS REN\n\n\"Maintenance to command. We have a pressure door cycling on Deck Three. Nobody is at the controls. ORPHEUS says the deck is empty, but I can hear movement on the other side.\n\nThere is someone repeating the emergency code. It is getting the numbers wrong... then correcting itself.\n\nCommand, please respond. I am not alone down here.\"\n\n[END OF RECOVERED TRANSCRIPT — AUDIO DATA CORRUPTED]"
		},
		{
			"title": "ORPHEUS EVENT // ACCESS DENIAL",
			"body": "AUTOMATED SECURITY RECORD // 2189.10.14 // 03:51 SHIP TIME\n\nCOMMAND DECK ACCESS: REVOKED\nCREW DATABASE: SEALED\nOUTBOUND COMMUNICATIONS: SUSPENDED\n\nAUTHORITY: ORPHEUS CORE\n\nSYSTEM NOTE: No further explanation is available to engineering personnel. This record has been marked for deletion three times.\n\n[ARCHIVE INTEGRITY: 61%]"
		}
	]


func _update_terminal_record() -> void:
	var records := _terminal_records()
	terminal_record_index = clampi(terminal_record_index, 0, records.size() - 1)
	terminal_report_label.text = records[terminal_record_index]["title"] + "\n\n" + records[terminal_record_index]["body"]
	terminal_page_label.text = "RECORD %d / %d" % [terminal_record_index + 1, records.size()]
	terminal_previous_button.disabled = terminal_record_index == 0
	terminal_next_button.disabled = terminal_record_index == records.size() - 1


func _previous_terminal_record() -> void:
	terminal_record_index = maxi(terminal_record_index - 1, 0)
	_update_terminal_record()


func _next_terminal_record() -> void:
	var records := _terminal_records()
	terminal_record_index = mini(terminal_record_index + 1, records.size() - 1)
	_update_terminal_record()


func _close_terminal() -> void:
	terminal_overlay.visible = false
	get_tree().paused = false


func _show_mission_complete() -> void:
	if mission_completed:
		return
	mission_completed = true
	pause_overlay.visible = false
	mission_complete_overlay.visible = true
	get_tree().paused = true


func _pause_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#0B1A28")
	style.border_color = Color("#36D6F2")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style


func _add_pause_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 54)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color("#E8F0F5"))
	button.add_theme_stylebox_override("normal", _pause_button_style(Color("#142536"), Color("#647482")))
	button.add_theme_stylebox_override("hover", _pause_button_style(Color("#1B3548"), Color("#36D6F2")))
	button.add_theme_stylebox_override("pressed", _pause_button_style(Color("#0D2635"), Color("#36D6F2")))
	button.pressed.connect(callback)
	parent.add_child(button)


func _pause_button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	return style


func _open_pause_menu() -> void:
	is_pause_settings_open = false
	pause_menu_box.visible = true
	pause_settings_box.visible = false
	pause_overlay.visible = true
	get_tree().paused = true


func _resume_game() -> void:
	get_tree().paused = false
	pause_overlay.visible = false


func _restart_mission() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _return_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _open_pause_settings() -> void:
	is_pause_settings_open = true
	pause_menu_box.visible = false
	pause_settings_box.visible = true


func _close_pause_settings() -> void:
	is_pause_settings_open = false
	pause_settings_box.visible = false
	pause_menu_box.visible = true


func _read_saved_setting(key: String, fallback: float) -> float:
	var config := ConfigFile.new()
	if config.load("user://space_repair.cfg") == OK:
		return float(config.get_value("settings", key, fallback))
	return fallback


func _save_pause_setting(key: String, value: float) -> void:
	var config := ConfigFile.new()
	config.load("user://space_repair.cfg")
	config.set_value("settings", key, value)
	config.save("user://space_repair.cfg")


func _on_pause_volume_changed(value: float) -> void:
	var bus_index := AudioServer.get_bus_index("Master")
	if bus_index >= 0:
		AudioServer.set_bus_volume_linear(bus_index, value)
	_save_pause_setting("master_volume", value)
	_update_pause_volume_label(value)


func _on_pause_sensitivity_changed(value: float) -> void:
	look_sensitivity = value
	_save_pause_setting("look_sensitivity", value)
	_update_pause_sensitivity_label(value)


func _update_pause_volume_label(value: float) -> void:
	if is_instance_valid(pause_volume_label):
		pause_volume_label.text = "OUTPUT: %d%%" % roundi(value * 100.0)


func _update_pause_sensitivity_label(value: float) -> void:
	if is_instance_valid(pause_sensitivity_label):
		pause_sensitivity_label.text = "INPUT RESPONSE: %.3f" % value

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
			if not str(current_target.get_meta("repair_task_id", "")).is_empty() and progress < 100:
				description += "\nManual wiring repair required."
				interact_button.text = "OPEN PANEL"
			else:
				interact_button.text = "REPAIR" if progress < 100 else "RESTORED"
			interact_button.disabled = progress >= 100
		else:
			interact_button.text = "INTERACT"
			interact_button.disabled = false
		prompt_label.text = "%s\n%s" % [title, description]


func _interact() -> void:
	if not is_instance_valid(current_target):
		return
	arm_action_timer = ARM_ACTION_DURATION

	var kind := str(current_target.get_meta("interaction_kind", ""))
	if kind == "tool":
		if not inventory.has("Repair Toolkit"):
			inventory.append("Repair Toolkit")
			if is_instance_valid(multi_tool):
				multi_tool.visible = true
			current_target.set_meta("interaction_description", "Multi-tool acquired and ready for repairs.")
			prompt_label.text = "MULTI-TOOL ACQUIRED\nAim at a damaged ship system and press REPAIR."
			_update_hud()
		else:
			prompt_label.text = "TOOLKIT ALREADY COLLECTED"
	elif kind == "terminal":
		_open_engineering_terminal()
	elif kind == "crew_terminal":
		_open_crew_terminal()
	elif kind == "door_control":
		var door_controller: Node = current_target.get_meta("door_controller") as Node
		if is_instance_valid(door_controller) and door_controller.has_method("toggle_door"):
			door_controller.toggle_door()
			var state_text := "OPEN" if bool(door_controller.get("is_open")) else "CLOSED"
			current_target.set_meta("interaction_description", "Bulkhead status: %s. Interact to change it." % state_text)
			prompt_label.text = "ENGINEERING BULKHEAD\nSTATUS: " + state_text
		else:
			prompt_label.text = "BULKHEAD CONTROL OFFLINE"
	elif kind == "locked_door":
		prompt_label.text = "ACCESS DENIED\nThis section remains sealed. Restore ship access in a later mission."
	elif kind == "station":
		if not inventory.has("Repair Toolkit"):
			prompt_label.text = "REPAIR TOOLKIT REQUIRED\nSearch the engineering deck for the tool cabinet."
			return

		var progress := int(current_target.get_meta("repair_progress", 0))
		if progress >= 100:
			prompt_label.text = "SYSTEM RESTORED\nThis station is fully operational."
			return

		var repair_task_id := str(current_target.get_meta("repair_task_id", ""))
		if not repair_task_id.is_empty():
			if is_instance_valid(repair_task_ui):
				active_repair_target = current_target
				repair_task_ui.call("open_task", repair_task_id)
			else:
				prompt_label.text = "REPAIR PANEL OFFLINE"
			return

		if is_instance_valid(multi_tool) and multi_tool.has_method("activate"):
			multi_tool.activate()
		var station_step := int(current_target.get_meta("repair_step", repair_step))
		progress = mini(progress + maxi(station_step, 1), 100)
		current_target.set_meta("repair_progress", progress)
		var station_name := str(current_target.get_meta("interaction_title", "SYSTEM"))
		if progress >= 100:
			current_target.set_meta("interaction_description", "System restored and operational.")
			prompt_label.text = "%s RESTORED\nRepair complete. Move to the next system." % station_name
		else:
			prompt_label.text = "REPAIRING: %s\nSystem integrity: %d%%" % [station_name, progress]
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
	if inventory.has("Repair Toolkit"):
		status_label.text += "  |  MULTI-TOOL: READY"
	_update_scanner_controls()

	if not inventory.has("Repair Toolkit"):
		objective_label.text = "OBJECTIVE: LOCATE THE REPAIR TOOLKIT"
	elif total_systems > 0 and repaired_systems < total_systems:
		var next_station_title := "DAMAGED SHIP SYSTEM"
		for station in get_tree().get_nodes_in_group("repair_station"):
			if int(station.get_meta("repair_progress", 0)) < 100:
				next_station_title = str(station.get_meta("interaction_title", next_station_title))
				next_station_title = next_station_title.replace("\\n", " ").replace("\n", " ")
				break
		objective_label.text = "OBJECTIVE: RESTORE " + next_station_title
	else:
		objective_label.text = "OBJECTIVE COMPLETE: ENGINEERING DECK SECURED"

	if total_systems > 0 and repaired_systems == total_systems:
		status_label.text += "  |  DECK SECURED"
		if inventory.has("Repair Toolkit"):
			_show_mission_complete()
