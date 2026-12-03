extends Node3D

# Phase 2: lightweight procedural engineering-deck environment.
# Geometry is generated once when the scene enters the tree.

var _wall_material: StandardMaterial3D
var _floor_trim_material: StandardMaterial3D
var _dark_material: StandardMaterial3D
var _screen_material: StandardMaterial3D
var _cyan_material: StandardMaterial3D
var _amber_material: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_room()
	_build_floor_details()
	_build_ceiling_lighting()
	_build_repair_stations()
	_build_tool_cabinet()
	_build_engineering_terminal()
	_build_corridor()


func _create_materials() -> void:
	_wall_material = _make_material(Color(0.105, 0.15, 0.21), 0.55, 0.35)
	_floor_trim_material = _make_material(Color(0.12, 0.22, 0.29), 0.65, 0.25)
	_dark_material = _make_material(Color(0.025, 0.04, 0.06), 0.35, 0.5)
	_screen_material = _make_material(Color(0.015, 0.075, 0.105), 0.2, 0.15, Color(0.0, 0.38, 0.55), 0.8)
	_cyan_material = _make_material(Color(0.05, 0.55, 0.72), 0.25, 0.2, Color(0.05, 0.65, 0.95), 1.8)
	_amber_material = _make_material(Color(0.75, 0.34, 0.08), 0.35, 0.25, Color(1.0, 0.32, 0.04), 1.3)


func _make_material(color: Color, metallic: float, roughness: float, emission_color: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = emission_energy
	return material


func _add_box(parent: Node3D, node_name: String, box_size: Vector3, box_position: Vector3, material: Material, with_collision: bool = false, rotation_y: float = 0.0) -> Node3D:
	var host: Node3D
	if with_collision:
		var body := StaticBody3D.new()
		body.name = node_name
		host = body
	else:
		var visual := MeshInstance3D.new()
		visual.name = node_name
		host = visual

	host.position = box_position
	host.rotation.y = rotation_y
	parent.add_child(host)

	var mesh_instance: MeshInstance3D
	if with_collision:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = "Visual"
		host.add_child(mesh_instance)
	else:
		mesh_instance = host as MeshInstance3D

	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material

	if with_collision:
		var collision := CollisionShape3D.new()
		collision.name = "Collision"
		var shape := BoxShape3D.new()
		shape.size = box_size
		collision.shape = shape
		host.add_child(collision)

	return host


func _build_room() -> void:
	# Perimeter walls leave a central airlock opening on the spawn side.
	_add_box(self, "PortWall", Vector3(0.25, 4.0, 12.0), Vector3(-8.9, 2.0, 0.0), _wall_material, true)
	_add_box(self, "StarboardWall", Vector3(0.25, 4.0, 12.0), Vector3(8.9, 2.0, 0.0), _wall_material, true)
	_add_box(self, "RearBulkhead", Vector3(18.0, 4.0, 0.25), Vector3(0.0, 2.0, -5.9), _wall_material, true)
	_add_box(self, "AirlockLeftWall", Vector3(7.6, 4.0, 0.25), Vector3(-5.2, 2.0, 5.9), _wall_material, true)
	_add_box(self, "AirlockRightWall", Vector3(7.6, 4.0, 0.25), Vector3(5.2, 2.0, 5.9), _wall_material, true)
	_add_box(self, "AirlockHeader", Vector3(2.8, 0.75, 0.25), Vector3(0.0, 3.625, 5.9), _wall_material, true)

	# Reinforced door frame and overhead lintel.
	_add_box(self, "AirlockFrameLeft", Vector3(0.18, 3.0, 0.42), Vector3(-1.4, 1.5, 5.68), _floor_trim_material)
	_add_box(self, "AirlockFrameRight", Vector3(0.18, 3.0, 0.42), Vector3(1.4, 1.5, 5.68), _floor_trim_material)
	_add_box(self, "AirlockDoorLight", Vector3(2.55, 0.09, 0.08), Vector3(0.0, 3.08, 5.43), _cyan_material)

	# Ceiling closes the room; lights sit just below it.
	_add_box(self, "Ceiling", Vector3(18.0, 0.2, 12.0), Vector3(0.0, 4.05, 0.0), _dark_material)
	_add_box(self, "PortUpperBeam", Vector3(18.0, 0.22, 0.28), Vector3(0.0, 3.78, -5.68), _floor_trim_material)
	_add_box(self, "StarboardUpperBeam", Vector3(18.0, 0.22, 0.28), Vector3(0.0, 3.78, 5.68), _floor_trim_material)


func _build_floor_details() -> void:
	# Visual floor inlays sit above the Phase 1 floor; no extra collision is needed.
	_add_box(self, "CenterWalkway", Vector3(2.2, 0.025, 9.5), Vector3(0.0, 0.015, -0.15), _floor_trim_material)
	_add_box(self, "WalkwayLeftGuide", Vector3(0.055, 0.03, 9.2), Vector3(-1.2, 0.025, -0.1), _cyan_material)
	_add_box(self, "WalkwayRightGuide", Vector3(0.055, 0.03, 9.2), Vector3(1.2, 0.025, -0.1), _cyan_material)

	for index in range(8):
		var z_position := 3.8 - float(index) * 1.05
		_add_box(self, "FloorPanel_%02d" % index, Vector3(0.72, 0.018, 0.035), Vector3(0.0, 0.035, z_position), _amber_material)

	# Service-bay floor borders.
	_add_box(self, "PortBayBorder", Vector3(0.07, 0.025, 3.4), Vector3(-7.25, 0.025, -2.45), _amber_material)
	_add_box(self, "StarboardBayBorder", Vector3(0.07, 0.025, 3.4), Vector3(7.25, 0.025, -2.45), _amber_material)
	_add_box(self, "EngineBayBorder", Vector3(5.2, 0.025, 0.07), Vector3(0.0, 0.025, -3.25), _amber_material)


func _build_ceiling_lighting() -> void:
	for index in range(4):
		var x_position := -6.0 + float(index) * 4.0
		_add_box(self, "CeilingLight_%02d" % index, Vector3(1.5, 0.055, 0.28), Vector3(x_position, 3.91, 0.0), _cyan_material)

	for index in range(3):
		var z_position := 3.2 - float(index) * 4.0
		var light := OmniLight3D.new()
		light.name = "DeckLight_%02d" % index
		light.position = Vector3(0.0, 3.55, z_position)
		light.light_color = Color(0.48, 0.72, 0.9)
		light.light_energy = 0.65
		light.omni_range = 6.5
		light.shadow_enabled = false
		add_child(light)


func _create_station(station_name: String, station_text: String, station_position: Vector3, station_rotation: float, accent: Color, accent_material: Material) -> void:
	var station := Node3D.new()
	station.name = station_name
	station.position = station_position
	station.rotation.y = station_rotation
	add_child(station)

	var console_body := _add_box(station, "ConsoleBase", Vector3(1.75, 1.15, 0.82), Vector3(0.0, 0.58, 0.0), _wall_material, true)
	console_body.add_to_group("interactable")
	console_body.add_to_group("repair_station")
	console_body.set_meta("interaction_title", station_text.replace("\\n", " "))
	console_body.set_meta("interaction_description", "Repair this damaged ship system.")
	console_body.set_meta("interaction_kind", "station")
	console_body.set_meta("repair_progress", 0)
	console_body.set_meta("repair_step", 25)
	_add_box(station, "ConsoleFoot", Vector3(1.9, 0.12, 0.9), Vector3(0.0, 0.08, 0.0), _dark_material)
	_add_box(station, "ConsoleScreen", Vector3(1.38, 0.72, 0.075), Vector3(0.0, 1.42, 0.405), _screen_material)
	_add_box(station, "ConsoleAccent", Vector3(1.42, 0.055, 0.09), Vector3(0.0, 1.82, 0.405), accent_material)
	_add_box(station, "StatusLightLeft", Vector3(0.12, 0.09, 0.07), Vector3(-0.58, 1.12, 0.455), accent_material)
	_add_box(station, "StatusLightRight", Vector3(0.12, 0.09, 0.07), Vector3(0.58, 1.12, 0.455), _cyan_material)

	var label := Label3D.new()
	label.name = "StationLabel"
	label.text = station_text
	label.position = Vector3(0.0, 2.12, 0.0)
	label.font_size = 42
	label.modulate = accent
	label.outline_size = 6
	label.pixel_size = 0.004
	station.add_child(label)

	var station_light := OmniLight3D.new()
	station_light.name = "StationGlow"
	station_light.position = Vector3(0.0, 1.45, 0.7)
	station_light.light_color = accent
	station_light.light_energy = 0.45
	station_light.omni_range = 2.8
	station_light.shadow_enabled = false
	station.add_child(station_light)


func _build_repair_stations() -> void:
	# Stations face inward toward the central walkway.
	_create_station("ElectricalStation", "ELECTRICAL\\nSYSTEM", Vector3(-7.75, 0.0, -2.25), PI / 2.0, Color(0.25, 0.8, 1.0), _cyan_material)
	_create_station("LifeSupportStation", "LIFE SUPPORT", Vector3(7.75, 0.0, -2.25), -PI / 2.0, Color(0.35, 1.0, 0.72), _cyan_material)
	_create_station("EngineStation", "ENGINE CONTROL", Vector3(0.0, 0.0, -4.75), 0.0, Color(1.0, 0.58, 0.2), _amber_material)


func _build_tool_cabinet() -> void:
	var cabinet := Node3D.new()
	cabinet.name = "ToolCabinet"
	cabinet.position = Vector3(-4.3, 0.0, 3.75)
	cabinet.rotation.y = PI
	add_child(cabinet)

	var cabinet_body := _add_box(cabinet, "CabinetBody", Vector3(1.35, 1.75, 0.62), Vector3(0.0, 0.88, 0.0), _wall_material, true)
	cabinet_body.add_to_group("interactable")
	cabinet_body.set_meta("interaction_title", "TOOL CABINET")
	cabinet_body.set_meta("interaction_description", "Collect a basic repair toolkit.")
	cabinet_body.set_meta("interaction_kind", "tool")
	_add_box(cabinet, "CabinetDoor", Vector3(1.12, 1.48, 0.06), Vector3(0.0, 0.9, 0.345), _dark_material)
	_add_box(cabinet, "CabinetStatusStrip", Vector3(0.82, 0.055, 0.07), Vector3(0.0, 1.52, 0.39), _cyan_material)
	_add_box(cabinet, "CabinetHandle", Vector3(0.07, 0.3, 0.07), Vector3(0.43, 0.9, 0.4), _amber_material)

	var label := Label3D.new()
	label.name = "CabinetLabel"
	label.text = "TOOLS"
	label.position = Vector3(0.0, 1.95, 0.0)
	label.font_size = 38
	label.modulate = Color(0.55, 0.82, 1.0)
	label.outline_size = 5
	label.pixel_size = 0.004
	cabinet.add_child(label)



func _build_engineering_terminal() -> void:
	var terminal := Node3D.new()
	terminal.name = "EngineeringDataTerminal"
	terminal.position = Vector3(4.3, 0.0, 3.75)
	terminal.rotation.y = PI
	add_child(terminal)

	var terminal_body := _add_box(terminal, "TerminalBase", Vector3(1.55, 1.05, 0.72), Vector3(0.0, 0.53, 0.0), _wall_material, true)
	terminal_body.add_to_group("interactable")
	terminal_body.set_meta("interaction_title", "ENGINEERING DATA TERMINAL")
	terminal_body.set_meta("interaction_description", "Access the last recorded engineering report.")
	terminal_body.set_meta("interaction_kind", "terminal")

	_add_box(terminal, "TerminalFoot", Vector3(1.7, 0.12, 0.82), Vector3(0.0, 0.08, 0.0), _dark_material)
	_add_box(terminal, "TerminalScreen", Vector3(1.28, 0.66, 0.07), Vector3(0.0, 1.28, 0.36), _screen_material)
	_add_box(terminal, "TerminalHeaderLight", Vector3(1.3, 0.045, 0.08), Vector3(0.0, 1.66, 0.36), _cyan_material)
	_add_box(terminal, "TerminalWarningLight", Vector3(0.1, 0.08, 0.07), Vector3(0.52, 0.98, 0.4), _amber_material)

	var label := Label3D.new()
	label.name = "TerminalLabel"
	label.text = "DATA ARCHIVE"
	label.position = Vector3(0.0, 1.92, 0.0)
	label.font_size = 34
	label.modulate = Color("#36D6F2")
	label.outline_size = 5
	label.pixel_size = 0.004
	terminal.add_child(label)

func _build_corridor() -> void:
	# Phase 10: connect the engineering deck to the forward ship corridor.
	# Placement is based on the optimized GLB's measured bounds.
	var corridor_scene := load("res://assets/sci-fi_corridor.glb") as PackedScene
	if corridor_scene == null:
		push_error("Could not load the forward corridor GLB.")
		return

	var corridor := corridor_scene.instantiate()
	corridor.name = "ForwardCorridor"
	corridor.scale = Vector3.ONE * 0.18
	corridor.rotation.y = PI / 2.0
	corridor.position = Vector3(-0.079, 0.02, 8.574)
	add_child(corridor)

	# The imported GLB is visual geometry; provide a simple walkable floor.
	var corridor_floor := StaticBody3D.new()
	corridor_floor.name = "ForwardCorridorFloor"
	corridor_floor.position = Vector3(0.0, -0.1, 7.93)
	add_child(corridor_floor)

	var floor_collision := CollisionShape3D.new()
	floor_collision.name = "Collision"
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(2.35, 0.2, 3.86)
	floor_collision.shape = floor_shape
	corridor_floor.add_child(floor_collision)

