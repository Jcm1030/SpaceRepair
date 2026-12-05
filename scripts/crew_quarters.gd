extends Node3D

# Phase 15: abandoned residential section, built from lightweight primitives.

var _hull: StandardMaterial3D
var _floor: StandardMaterial3D
var _steel: StandardMaterial3D
var _panel: StandardMaterial3D
var _dark: StandardMaterial3D
var _screen: StandardMaterial3D
var _cyan: StandardMaterial3D
var _amber: StandardMaterial3D
var _emergency: StandardMaterial3D


func _ready() -> void:
	_create_materials()
	_build_shell()
	_build_cabins()
	_build_abandoned_details()
	_build_terminal()
	_build_scanner_clue()
	_build_restricted_section()
	_build_emergency_lighting()


func _create_materials() -> void:
	_hull = _material(Color("#354451"), 0.65, 0.48)
	_floor = _material(Color("#202D38"), 0.78, 0.5)
	_steel = _material(Color("#71818B"), 0.72, 0.32)
	_panel = _material(Color("#263744"), 0.58, 0.55)
	_dark = _material(Color("#101A23"), 0.35, 0.72)
	_screen = _material(Color("#123B49"), 0.25, 0.35, Color("#087F9D"), 0.35)
	_cyan = _material(Color("#36D6F2"), 0.25, 0.28, Color("#36D6F2"), 0.7)
	_amber = _material(Color("#C58A3B"), 0.45, 0.5, Color("#A65B20"), 0.25)
	_emergency = _material(Color("#8D2927"), 0.25, 0.5, Color("#A52B24"), 0.45)


func _material(color: Color, metallic: float, roughness: float, emission: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metallic
	result.roughness = roughness
	if energy > 0.0:
		result.emission_enabled = true
		result.emission = emission
		result.emission_energy_multiplier = energy
	return result


func _add_box(parent: Node3D, node_name: String, box_size: Vector3, box_position: Vector3, material: Material, with_collision: bool = false, rotation_y: float = 0.0) -> Node3D:
	var host: Node3D
	var mesh_instance := MeshInstance3D.new()
	if with_collision:
		var body := StaticBody3D.new()
		body.name = node_name
		host = body
		mesh_instance.name = "Visual"
	else:
		mesh_instance.name = node_name
		host = mesh_instance
	host.position = box_position
	host.rotation.y = rotation_y
	parent.add_child(host)
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	if with_collision:
		host.add_child(mesh_instance)
		var collision := CollisionShape3D.new()
		collision.name = "Collision"
		var shape := BoxShape3D.new()
		shape.size = box_size
		collision.shape = shape
		host.add_child(collision)
	return host


func _build_shell() -> void:
	# Room footprint is 10 m wide; entrance is centered and 4.4 m clear.
	_add_box(self, "CrewQuartersFloor", Vector3(10.0, 0.2, 17.0), Vector3(0.0, -0.1, 0.25), _floor, true)
	_add_box(self, "PortWall", Vector3(0.2, 3.5, 17.0), Vector3(-5.0, 1.75, 0.25), _hull, true)
	_add_box(self, "StarboardWall", Vector3(0.2, 3.5, 17.0), Vector3(5.0, 1.75, 0.25), _hull, true)
	_add_box(self, "RearWall", Vector3(10.0, 3.5, 0.2), Vector3(0.0, 1.75, 8.65), _hull, true)
	_add_box(self, "EntrancePortWall", Vector3(2.8, 3.5, 0.2), Vector3(-3.6, 1.75, -8.15), _hull, true)
	_add_box(self, "EntranceStarboardWall", Vector3(2.8, 3.5, 0.2), Vector3(3.6, 1.75, -8.15), _hull, true)
	_add_box(self, "EntranceHeader", Vector3(4.4, 0.1, 0.2), Vector3(0.0, 3.45, -8.15), _hull, true)
	_add_box(self, "Ceiling", Vector3(10.0, 0.2, 17.0), Vector3(0.0, 3.5, 0.25), _dark, true)
	_add_box(self, "CenterWalkway", Vector3(2.4, 0.025, 15.2), Vector3(0.0, 0.015, 0.2), _steel)
	_add_box(self, "WalkwayGuide", Vector3(0.045, 0.03, 14.8), Vector3(0.0, 0.035, 0.2), _cyan)


func _build_cabins() -> void:
	# Open cabin bays flank a clear central route.
	for cabin_side in range(2):
		var side := -1.0 if cabin_side == 0 else 1.0
		var x := side * 3.45
		for index in range(2):
			var z := -3.4 + float(index) * 5.0
			_add_box(self, "CabinDivider_%d_%d" % [int(side), index], Vector3(2.65, 2.35, 0.12), Vector3(x, 1.175, z), _panel, true)
			_add_box(self, "BunkFrame_%d_%d" % [int(side), index], Vector3(1.85, 0.22, 0.82), Vector3(x, 0.42, z + 1.15), _steel)
			_add_box(self, "BunkMattress_%d_%d" % [int(side), index], Vector3(1.72, 0.18, 0.72), Vector3(x, 0.61, z + 1.15), _dark)
			_add_box(self, "CabinLocker_%d_%d" % [int(side), index], Vector3(0.58, 1.65, 0.58), Vector3(side * 4.25, 0.825, z - 0.45), _hull, true)
			_add_box(self, "LockerPanel_%d_%d" % [int(side), index], Vector3(0.04, 1.35, 0.42), Vector3(side * 4.0, 0.84, z - 0.45), _steel)


func _build_abandoned_details() -> void:
	# Left-behind belongings and interrupted routines; small props remain visual-only.
	_add_box(self, "OverturnedChairSeat", Vector3(0.72, 0.16, 0.72), Vector3(2.35, 0.42, 1.7), _steel, false, 0.48)
	_add_box(self, "OverturnedChairBack", Vector3(0.72, 0.75, 0.14), Vector3(2.62, 0.78, 1.88), _panel, false, 0.48)
	_add_box(self, "OpenStorageCase", Vector3(0.9, 0.22, 0.62), Vector3(-1.8, 0.12, 4.2), _dark)
	_add_box(self, "ScatteredDatapad", Vector3(0.32, 0.035, 0.24), Vector3(1.45, 0.045, -1.8), _screen, false, -0.32)
	_add_box(self, "DroppedMedicalKit", Vector3(0.48, 0.22, 0.34), Vector3(2.9, 0.13, -2.2), _emergency, false, 0.22)
	_add_box(self, "LooseSupplyBox", Vector3(0.58, 0.48, 0.55), Vector3(-2.15, 0.24, 5.7), _panel, false, -0.18)
	_add_box(self, "CeilingDamagePanel", Vector3(1.35, 0.035, 0.85), Vector3(3.0, 3.365, 5.2), _steel, false, 0.16)
	_add_box(self, "WallWarningStrip", Vector3(0.05, 0.8, 0.04), Vector3(4.82, 2.2, 6.6), _emergency)


func _build_terminal() -> void:
	var terminal := Node3D.new()
	terminal.name = "CrewSecurityTerminal"
	terminal.position = Vector3(-2.75, 0.0, -0.8)
	terminal.rotation.y = PI / 2.0
	add_child(terminal)
	var body := _add_box(terminal, "CrewTerminal", Vector3(1.35, 1.05, 0.72), Vector3(0.0, 0.55, 0.0), _hull, true) as StaticBody3D
	body.add_to_group("interactable")
	body.set_meta("interaction_title", "CREW SECURITY TERMINAL")
	body.set_meta("interaction_description", "Recover the last crew status entry.")
	body.set_meta("interaction_kind", "crew_terminal")
	_add_box(terminal, "TerminalFoot", Vector3(1.48, 0.12, 0.8), Vector3(0.0, 0.08, 0.0), _dark)
	_add_box(terminal, "TerminalScreen", Vector3(1.12, 0.62, 0.055), Vector3(0.0, 1.18, 0.36), _screen)
	_add_box(terminal, "TerminalStatus", Vector3(0.9, 0.045, 0.06), Vector3(0.0, 1.55, 0.36), _emergency)


func _build_scanner_clue() -> void:
	var clue := Node3D.new()
	clue.name = "CrewQuartersDisturbance"
	clue.position = Vector3(0.0, 1.2, 2.4)
	clue.add_to_group("scan_clue")
	clue.set_meta("scan_id", "crew_quarters_disturbance_01")
	clue.set_meta("scan_title", "Crew Quarters Signal Residue")
	clue.set_meta("scan_description", "A damaged crew comms relay contains a burst of signal response traffic. The crew acknowledged an instruction to remain in their quarters and avoid the sealed restricted section. The final reply is cut off mid-sentence.")
	clue.set_meta("scan_category", "CREW EVIDENCE")
	clue.set_meta("scan_hidden", true)
	add_child(clue)
	var marker := MeshInstance3D.new()
	marker.name = "SignalResidueMarker"
	var sphere := SphereMesh.new()
	sphere.radius = 0.075
	sphere.height = 0.15
	sphere.radial_segments = 8
	sphere.rings = 4
	marker.mesh = sphere
	marker.material_override = _cyan
	clue.add_child(marker)


func _build_restricted_section() -> void:
	_add_box(self, "RestrictedFrameLeft", Vector3(0.18, 3.1, 0.3), Vector3(-1.45, 1.55, 8.35), _steel)
	_add_box(self, "RestrictedFrameRight", Vector3(0.18, 3.1, 0.3), Vector3(1.45, 1.55, 8.35), _steel)
	var door := _add_box(self, "RestrictedAccessDoor", Vector3(2.7, 2.9, 0.24), Vector3(0.0, 1.45, 8.35), _hull, true) as StaticBody3D
	door.add_to_group("interactable")
	door.set_meta("interaction_title", "RESTRICTED CREW SECTION")
	door.set_meta("interaction_description", "Security lockout active.")
	door.set_meta("interaction_kind", "locked_door")
	_add_box(door, "RestrictedDoorInset", Vector3(2.4, 2.55, 0.05), Vector3(0.0, 0.0, -0.15), _panel)
	_add_box(door, "RestrictedDoorStatus", Vector3(0.85, 0.06, 0.04), Vector3(0.0, 0.95, -0.19), _emergency)


func _build_emergency_lighting() -> void:
	for index in range(3):
		var light := OmniLight3D.new()
		light.name = "EmergencyLight_%d" % index
		light.position = Vector3(0.0, 3.0, -4.5 + float(index) * 5.0)
		light.light_color = Color(0.72, 0.18, 0.14)
		light.light_energy = 0.32
		light.omni_range = 5.5
		light.shadow_enabled = false
		add_child(light)
