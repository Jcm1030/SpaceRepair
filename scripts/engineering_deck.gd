extends Node3D

const CREW_QUARTERS_SCENE: PackedScene = preload("res://scenes/crew_quarters.tscn")
const LIFE_SUPPORT_SCENE: PackedScene = preload("res://scenes/life_support_room.tscn")
const MEDICAL_SCENE: PackedScene = preload("res://scenes/medical_bay.tscn")
const ENGINE_SCENE: PackedScene = preload("res://scenes/engine_room.tscn")
const COMMUNICATIONS_SCENE: PackedScene = preload("res://scenes/communications_room.tscn")
const COMMAND_SCENE: PackedScene = preload("res://scenes/command_deck.tscn")

# Phase 2: lightweight procedural engineering-deck environment.
# Geometry is generated once when the scene enters the tree.

var _wall_material: StandardMaterial3D
var _floor_material: StandardMaterial3D
var _steel_material: StandardMaterial3D
var _panel_material: StandardMaterial3D
var _panel_light_material: StandardMaterial3D
var _floor_trim_material: StandardMaterial3D
var _dark_material: StandardMaterial3D
var _screen_material: StandardMaterial3D
var _cyan_material: StandardMaterial3D
var _green_material: StandardMaterial3D
var _amber_material: StandardMaterial3D
var _hazard_material: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_room()
	_build_floor_details()
	_build_wall_panels()
	_build_ceiling_lighting()
	_build_repair_stations()
	_build_tool_cabinet()
	_build_engineering_terminal()
	_build_signal_trace_clue()

	_build_maintenance_corridor()



func _create_materials() -> void:
	var materials := SciFiMaterialLibrary.create_set()
	_wall_material = materials["hull"]
	_floor_material = materials["floor"]
	_steel_material = materials["steel"]
	_panel_material = materials["panel"]
	_panel_light_material = materials["panel_light"]
	_floor_trim_material = materials["floor_trim"]
	_dark_material = materials["dark"]
	_screen_material = materials["screen"]
	_cyan_material = materials["cyan"]
	_green_material = materials["green"]
	_amber_material = materials["amber"]
	_hazard_material = materials["hazard"]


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

	# Subtle floor plating and maintenance access panels.
	for index in range(6):
		var z_position := 4.25 - float(index) * 1.65
		_add_box(self, "FloorServicePlate_%02d" % index, Vector3(0.58, 0.012, 0.72), Vector3(-3.15, 0.012, z_position), _panel_material)
		_add_box(self, "FloorServicePlateR_%02d" % index, Vector3(0.58, 0.012, 0.72), Vector3(3.15, 0.012, z_position), _panel_material)

	# Service-bay floor borders.
	_add_box(self, "PortBayBorder", Vector3(0.07, 0.025, 3.4), Vector3(-7.25, 0.025, -2.45), _amber_material)
	_add_box(self, "StarboardBayBorder", Vector3(0.07, 0.025, 3.4), Vector3(7.25, 0.025, -2.45), _amber_material)
	_add_box(self, "EngineBayBorder", Vector3(5.2, 0.025, 0.07), Vector3(0.0, 0.025, -3.25), _amber_material)


func _build_wall_panels() -> void:
	# Recessed-looking armor plates, seams and service indicators.
	for index in range(5):
		var z_position := -4.65 + float(index) * 2.3
		_add_box(self, "PortWallPanel_%02d" % index, Vector3(0.045, 1.65, 1.72), Vector3(-8.735, 2.05, z_position), _panel_material)
		_add_box(self, "StarboardWallPanel_%02d" % index, Vector3(0.045, 1.65, 1.72), Vector3(8.735, 2.05, z_position), _panel_material)
		_add_box(self, "PortPanelSeam_%02d" % index, Vector3(0.055, 0.035, 1.55), Vector3(-8.70, 1.18, z_position), _steel_material)
		_add_box(self, "StarboardPanelSeam_%02d" % index, Vector3(0.055, 0.035, 1.55), Vector3(8.70, 1.18, z_position), _steel_material)

	# Rear bulkhead receives a central equipment panel and status bars.
	_add_box(self, "RearBulkheadPanel", Vector3(5.2, 1.8, 0.045), Vector3(0.0, 2.0, -5.735), _panel_material)
	_add_box(self, "RearPanelTopTrim", Vector3(5.35, 0.055, 0.06), Vector3(0.0, 2.96, -5.69), _steel_material)
	_add_box(self, "RearPanelStatus", Vector3(1.4, 0.045, 0.06), Vector3(0.0, 1.12, -5.69), _green_material)

	# Amber safety plates flank the airlock.
	_add_box(self, "AirlockHazardLeft", Vector3(0.055, 0.42, 0.035), Vector3(-1.62, 2.55, 5.42), _hazard_material)
	_add_box(self, "AirlockHazardRight", Vector3(0.055, 0.42, 0.035), Vector3(1.62, 2.55, 5.42), _hazard_material)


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


func _create_station(station_name: String, station_text: String, station_position: Vector3, station_rotation: float, accent: Color, accent_material: Material, repair_task_id: String = "") -> void:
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
	if not repair_task_id.is_empty():
		console_body.set_meta("repair_task_id", repair_task_id)
	_add_box(station, "ConsoleFoot", Vector3(1.9, 0.12, 0.9), Vector3(0.0, 0.08, 0.0), _dark_material)
	_add_box(station, "ConsoleArmor", Vector3(1.82, 0.12, 0.86), Vector3(0.0, 0.19, 0.0), _steel_material)
	_add_box(station, "ConsoleScreen", Vector3(1.38, 0.72, 0.075), Vector3(0.0, 1.42, 0.405), _screen_material)
	_add_box(station, "ConsoleAccent", Vector3(1.42, 0.055, 0.09), Vector3(0.0, 1.82, 0.405), accent_material)
	_add_box(station, "StatusLightLeft", Vector3(0.12, 0.09, 0.07), Vector3(-0.58, 1.12, 0.455), accent_material)
	_add_box(station, "StatusLightRight", Vector3(0.12, 0.09, 0.07), Vector3(0.58, 1.12, 0.455), _green_material)
	_add_box(station, "ScreenBezel", Vector3(1.5, 0.82, 0.055), Vector3(0.0, 1.42, 0.365), _steel_material)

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
	# Electrical distribution remains in Engineering. Life Support and Engine Control
	# now live in their own physical rooms elsewhere on the ship.
	_create_station("ElectricalStation", "ELECTRICAL\\nSYSTEM", Vector3(-7.75, 0.0, -2.25), PI / 2.0, Color(0.25, 0.8, 1.0), _cyan_material, "electrical_junction")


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
	_add_box(cabinet, "CabinetDoor", Vector3(1.12, 1.48, 0.06), Vector3(0.0, 0.9, 0.345), _panel_material)
	_add_box(cabinet, "CabinetEdge", Vector3(1.2, 1.56, 0.035), Vector3(0.0, 0.9, 0.31), _steel_material)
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



func _build_signal_trace_clue() -> void:
	var clue := Node3D.new()
	clue.name = "HiddenSignalTrace"
	clue.position = Vector3(2.15, 0.42, -4.25)
	clue.add_to_group("scan_clue")
	clue.set_meta("scan_id", "eng_deck_signal_trace_01")
	clue.set_meta("scan_title", "Unregistered Signal Trace")
	clue.set_meta("scan_description", "A narrow-band pulse is leaking from a damaged service conduit. Its timing changes when the ship's internal network broadcasts, as if something is listening for a reply.")
	clue.set_meta("scan_category", "SIGNAL EVIDENCE")
	clue.set_meta("scan_hidden", true)
	add_child(clue)

	# The marker is deliberately subtle; it has no collision and is not highlighted
	# until the scanner records the discovery.
	var trace := MeshInstance3D.new()
	trace.name = "TraceMarker"
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.055
	marker_mesh.height = 0.11
	marker_mesh.radial_segments = 8
	marker_mesh.rings = 4
	trace.mesh = marker_mesh
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color("#173B49")
	marker_material.emission_enabled = true
	marker_material.emission = Color("#087F9D")
	marker_material.emission_energy_multiplier = 0.12
	trace.material_override = marker_material
	clue.add_child(trace)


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
	_add_box(terminal, "TerminalArmor", Vector3(1.62, 0.09, 0.76), Vector3(0.0, 0.17, 0.0), _steel_material)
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


func _build_maintenance_corridor() -> void:
	# Phase 18: a continuous central ship spine with dedicated section branches.
	const CORRIDOR_START := 6.0
	const CORRIDOR_END := 82.0
	const DOOR_HALF_WIDTH := 2.2
	const CREW_Z := 24.0
	const LIFE_SUPPORT_Z := 15.0
	const MEDICAL_Z := 34.0
	const ENGINE_Z := 42.0
	const COMMS_Z := 60.0

	# Leave a stairwell opening at the Engine Room access point.
	var stair_start := ENGINE_Z - 4.2
	var stair_end := ENGINE_Z + 4.2
	_add_box(self, "MainShipCorridorFloorForward", Vector3(4.4, 0.2, stair_start - CORRIDOR_START), Vector3(0.0, -0.1, (CORRIDOR_START + stair_start) * 0.5), _floor_material, true)
	_add_box(self, "MainShipCorridorFloorAft", Vector3(4.4, 0.2, CORRIDOR_END - stair_end), Vector3(0.0, -0.1, (stair_end + CORRIDOR_END) * 0.5), _floor_material, true)
	_add_box(self, "EngineStairwellPortEdge", Vector3(1.0, 0.2, stair_end - stair_start), Vector3(-1.7, -0.1, ENGINE_Z), _floor_material, true)
	_add_box(self, "EngineStairwellStarboardEdge", Vector3(1.0, 0.2, stair_end - stair_start), Vector3(1.7, -0.1, ENGINE_Z), _floor_material, true)
	_add_box(self, "MainShipCorridorCeiling", Vector3(4.4, 0.2, CORRIDOR_END - CORRIDOR_START), Vector3(0.0, 3.5, (CORRIDOR_START + CORRIDOR_END) * 0.5), _dark_material, true)
	_build_corridor_wall(-1.0, [CREW_Z, COMMS_Z], CORRIDOR_START, CORRIDOR_END, DOOR_HALF_WIDTH)
	_build_corridor_wall(1.0, [LIFE_SUPPORT_Z, MEDICAL_Z], CORRIDOR_START, CORRIDOR_END, DOOR_HALF_WIDTH)
	_build_lower_engine_access(ENGINE_Z)

	# Main corridor guidance, repeated floor plates and ceiling lights.
	_add_box(self, "CorridorCenterGuide", Vector3(0.07, 0.025, 74.0), Vector3(0.0, 0.015, 44.0), _cyan_material)
	_add_box(self, "CorridorLeftGuide", Vector3(0.045, 0.025, 74.0), Vector3(-1.65, 0.015, 44.0), _amber_material)
	_add_box(self, "CorridorRightGuide", Vector3(0.045, 0.025, 74.0), Vector3(1.65, 0.015, 44.0), _amber_material)
	for index in range(30):
		var corridor_z := 7.8 + float(index) * 2.45
		_add_box(self, "CorridorFloorPlate_%02d" % index, Vector3(2.9, 0.018, 0.055), Vector3(0.0, 0.025, corridor_z), _steel_material)
	for index in range(10):
		var light_z := 9.0 + float(index) * 7.2
		_add_box(self, "CorridorCeilingStrip_%02d" % index, Vector3(1.2, 0.055, 0.24), Vector3(0.0, 3.36, light_z), _cyan_material)
		var corridor_light := OmniLight3D.new()
		corridor_light.name = "CorridorLight_%02d" % index
		corridor_light.position = Vector3(0.0, 3.0, light_z)
		corridor_light.light_color = Color(0.35, 0.68, 0.85)
		corridor_light.light_energy = 0.55
		corridor_light.omni_range = 5.0
		corridor_light.shadow_enabled = false
		add_child(corridor_light)

	# Room entrances: Crew Quarters is moved into the port-side residential wing.
	_build_section_bulkhead("CrewQuarters", -1.0, CREW_Z, "CREW QUARTERS", "Residential section access.", true)
	_build_section_bulkhead("LifeSupport", 1.0, LIFE_SUPPORT_Z, "LIFE SUPPORT", "Oxygen regulation and atmosphere control.", true)
	_build_section_bulkhead("MedicalBay", 1.0, MEDICAL_Z, "MEDICAL BAY", "Medical systems and emergency treatment.", true)
	_build_section_bulkhead("Communications", -1.0, COMMS_Z, "COMMUNICATIONS", "Signal routing and long-range transmission.", true)

	# Dedicated section scenes are physically separate spaces, not consoles in Engineering.
	var crew_quarters := CREW_QUARTERS_SCENE.instantiate() as Node3D
	crew_quarters.name = "CrewQuarters"
	crew_quarters.position = Vector3(-10.35, 0.0, CREW_Z)
	crew_quarters.rotation.y = -PI / 2.0
	add_child(crew_quarters)

	var life_support_room := LIFE_SUPPORT_SCENE.instantiate() as Node3D
	life_support_room.position = Vector3(10.7, 0.0, LIFE_SUPPORT_Z)
	life_support_room.rotation.y = PI / 2.0
	add_child(life_support_room)

	var medical_room := MEDICAL_SCENE.instantiate() as Node3D
	medical_room.position = Vector3(10.7, 0.0, MEDICAL_Z)
	medical_room.rotation.y = PI / 2.0
	add_child(medical_room)

	var engine_room := ENGINE_SCENE.instantiate() as Node3D
	engine_room.position = Vector3(-10.7, -4.2, ENGINE_Z)
	engine_room.rotation.y = -PI / 2.0
	add_child(engine_room)

	var communications_room := COMMUNICATIONS_SCENE.instantiate() as Node3D
	communications_room.position = Vector3(-10.7, 0.0, COMMS_Z)
	communications_room.rotation.y = -PI / 2.0
	add_child(communications_room)

	# The Command Deck terminates the central spine and has a full-width entrance.
	_add_box(self, "CommandApproachPortWall", Vector3(7.8, 3.5, 0.2), Vector3(-6.1, 1.75, CORRIDOR_END), _wall_material, true)
	_add_box(self, "CommandApproachStarboardWall", Vector3(7.8, 3.5, 0.2), Vector3(6.1, 1.75, CORRIDOR_END), _wall_material, true)
	_build_end_bulkhead()
	var command_room := COMMAND_SCENE.instantiate() as Node3D
	command_room.position = Vector3(0.0, 0.0, 90.5)
	add_child(command_room)



func _build_lower_engine_access(engine_z: float) -> void:
	# A full-width stair opening connects the upper corridor to the lower engine deck.
	var stair_count := 15
	for index in range(stair_count):
		var step := _add_box(
			self,
			"EngineAccessStep_%02d" % index,
			Vector3(2.25, 0.35, 0.62),
			Vector3(0.0, -0.15 - float(index) * 0.28, engine_z - 4.0 + float(index) * 0.5),
			_steel_material,
			true
		)
		step.add_to_group("walkable_stairs")
	_add_box(self, "EngineStairPortRail", Vector3(0.12, 1.05, 8.0), Vector3(-1.22, -1.75, engine_z), _steel_material, true)
	_add_box(self, "EngineStairStarboardRail", Vector3(0.12, 1.05, 8.0), Vector3(1.22, -1.75, engine_z), _steel_material, true)

	# Lower landing meets the Engine Room's east-side doorway.
	_add_box(self, "LowerEngineLanding", Vector3(6.0, 0.2, 9.0), Vector3(-1.0, -4.3, engine_z), _floor_material, true)
	_add_box(self, "LowerEngineLandingGuide", Vector3(0.06, 0.025, 7.5), Vector3(-1.0, -4.185, engine_z), _amber_material)
	_add_box(self, "LowerEngineAccessSign", Vector3(2.2, 0.12, 0.08), Vector3(0.0, 2.9, engine_z - 5.3), _cyan_material)
	var access_label := Label3D.new()
	access_label.name = "LowerDeckAccessLabel"
	access_label.text = "LOWER DECK // ENGINE ACCESS"
	access_label.position = Vector3(0.0, 3.05, engine_z - 5.3)
	access_label.font_size = 24
	access_label.modulate = Color("#36D6F2")
	access_label.outline_size = 5
	access_label.pixel_size = 0.004
	add_child(access_label)


func _build_corridor_wall(side: float, door_positions: Array, corridor_start: float, corridor_end: float, door_half_width: float) -> void:
	var cursor := corridor_start
	for index in range(door_positions.size()):
		var door_z := float(door_positions[index])
		var segment_end := door_z - door_half_width
		var segment_length := segment_end - cursor
		if segment_length > 0.1:
			_add_box(self, "CorridorWall_%s_%02d" % ["Port" if side < 0.0 else "Starboard", index], Vector3(0.2, 3.5, segment_length), Vector3(side * 2.2, 1.75, cursor + segment_length * 0.5), _wall_material, true)
		cursor = door_z + door_half_width
	var final_length := corridor_end - cursor
	if final_length > 0.1:
		_add_box(self, "CorridorWall_%s_End" % ["Port" if side < 0.0 else "Starboard"], Vector3(0.2, 3.5, final_length), Vector3(side * 2.2, 1.75, cursor + final_length * 0.5), _wall_material, true)


func _build_section_bulkhead(section_id: String, side: float, door_z: float, section_title: String, description: String, initially_open: bool) -> void:
	var controller := Node3D.new()
	controller.name = section_id + "Bulkhead"
	controller.position = Vector3(side * 2.2, 0.0, door_z)
	controller.rotation.y = PI / 2.0
	controller.set_script(load("res://scripts/sliding_bulkhead.gd"))
	controller.set("initially_open", initially_open)
	controller.set("open_offset", 3.35)
	controller.set("closed_offset", 1.1)
	var left_panel := _add_box(controller, "LeftPanel", Vector3(2.2, 3.1, 0.16), Vector3(-1.1, 1.55, 0.0), _steel_material, true) as StaticBody3D
	var right_panel := _add_box(controller, "RightPanel", Vector3(2.2, 3.1, 0.16), Vector3(1.1, 1.55, 0.0), _steel_material, true) as StaticBody3D
	_add_box(left_panel, "PanelInset", Vector3(1.98, 2.76, 0.035), Vector3(0.0, 0.0, -0.1), _panel_material)
	_add_box(right_panel, "PanelInset", Vector3(1.98, 2.76, 0.035), Vector3(0.0, 0.0, -0.1), _panel_material)
	add_child(controller)

	var control := _add_box(self, section_id + "DoorControl", Vector3(0.36, 0.58, 0.16), Vector3(side * 2.02, 1.42, door_z - 2.85), _panel_light_material, true, PI / 2.0 if side > 0.0 else -PI / 2.0) as StaticBody3D
	control.add_to_group("interactable")
	control.set_meta("interaction_title", section_title + " BULKHEAD")
	control.set_meta("interaction_description", description)
	control.set_meta("interaction_kind", "door_control")
	control.set_meta("door_controller", controller)
	_add_box(control, "ControlScreen", Vector3(0.16, 0.22, 0.035), Vector3(0.0, 0.08, -0.09), _cyan_material)


func _build_end_bulkhead() -> void:
	var controller := Node3D.new()
	controller.name = "CommandDeckBulkhead"
	controller.position = Vector3(0.0, 0.0, 82.0)
	controller.set_script(load("res://scripts/sliding_bulkhead.gd"))
	controller.set("initially_open", true)
	controller.set("open_offset", 3.35)
	controller.set("closed_offset", 1.1)
	var left_panel := _add_box(controller, "LeftPanel", Vector3(2.2, 3.1, 0.16), Vector3(-1.1, 1.55, 0.0), _steel_material, true) as StaticBody3D
	var right_panel := _add_box(controller, "RightPanel", Vector3(2.2, 3.1, 0.16), Vector3(1.1, 1.55, 0.0), _steel_material, true) as StaticBody3D
	_add_box(left_panel, "PanelInset", Vector3(1.98, 2.76, 0.035), Vector3(0.0, 0.0, -0.1), _panel_material)
	_add_box(right_panel, "PanelInset", Vector3(1.98, 2.76, 0.035), Vector3(0.0, 0.0, -0.1), _panel_material)
	add_child(controller)
	var control := _add_box(self, "CommandDeckDoorControl", Vector3(0.36, 0.58, 0.16), Vector3(2.02, 1.42, 80.9), _panel_light_material, true, PI / 2.0) as StaticBody3D
	control.add_to_group("interactable")
	control.set_meta("interaction_title", "COMMAND DECK BULKHEAD")
	control.set_meta("interaction_description", "Operate the command deck access bulkhead.")
	control.set_meta("interaction_kind", "door_control")
	control.set_meta("door_controller", controller)
	_add_box(control, "ControlScreen", Vector3(0.16, 0.22, 0.035), Vector3(0.0, 0.08, -0.09), _cyan_material)

