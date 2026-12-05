extends Node3D

@export var section_title: String = "SHIP SECTION"
@export var section_code: String = "SECTION"
@export var repair_task_id: String = ""
@export var room_width: float = 10.0
@export var room_depth: float = 17.0
@export var accent_color: Color = Color(0.2, 0.8, 1.0)
@export var station_description: String = "Inspect and repair this ship system."

var _hull: StandardMaterial3D
var _floor: StandardMaterial3D
var _steel: StandardMaterial3D
var _panel: StandardMaterial3D
var _dark: StandardMaterial3D
var _screen: StandardMaterial3D
var _accent: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_shell()
	_build_section_identity()
	_build_equipment()
	_build_station()
	_build_lighting()

func _material(color: Color, metallic: float = 0.55, roughness: float = 0.5, emission: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metallic
	result.roughness = roughness
	if energy > 0.0:
		result.emission_enabled = true
		result.emission = emission
		result.emission_energy_multiplier = energy
	return result

func _create_materials() -> void:
	_hull = _material(Color("#354451"), 0.65, 0.48)
	_floor = _material(Color("#202D38"), 0.78, 0.5)
	_steel = _material(Color("#71818B"), 0.72, 0.32)
	_panel = _material(Color("#263744"), 0.58, 0.55)
	_dark = _material(Color("#101A23"), 0.35, 0.72)
	_screen = _material(Color("#123B49"), 0.25, 0.35, accent_color, 0.35)
	_accent = _material(accent_color, 0.3, 0.35, accent_color, 0.65)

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
	var half_width := room_width * 0.5
	var half_depth := room_depth * 0.5
	var entrance_half_width := 2.2
	_add_box(self, "RoomFloor", Vector3(room_width, 0.2, room_depth), Vector3(0.0, -0.1, 0.25), _floor, true)
	_add_box(self, "PortWall", Vector3(0.2, 3.5, room_depth), Vector3(-half_width, 1.75, 0.25), _hull, true)
	_add_box(self, "StarboardWall", Vector3(0.2, 3.5, room_depth), Vector3(half_width, 1.75, 0.25), _hull, true)
	if section_code == "COMMAND":
		_build_command_viewport(half_width, half_depth)
	else:
		_add_box(self, "RearWall", Vector3(room_width, 3.5, 0.2), Vector3(0.0, 1.75, half_depth), _hull, true)
	_add_box(self, "EntrancePortWall", Vector3(maxf(half_width - entrance_half_width, 0.1), 3.5, 0.2), Vector3(-(half_width + entrance_half_width) * 0.5, 1.75, -half_depth), _hull, true)
	_add_box(self, "EntranceStarboardWall", Vector3(maxf(half_width - entrance_half_width, 0.1), 3.5, 0.2), Vector3((half_width + entrance_half_width) * 0.5, 1.75, -half_depth), _hull, true)
	_add_box(self, "EntranceHeader", Vector3(entrance_half_width * 2.0, 0.1, 0.2), Vector3(0.0, 3.45, -half_depth), _hull, true)
	_add_box(self, "Ceiling", Vector3(room_width, 0.2, room_depth), Vector3(0.0, 3.5, 0.25), _dark, true)
	_add_box(self, "CenterWalkway", Vector3(2.4, 0.025, room_depth - 1.8), Vector3(0.0, 0.015, 0.25), _steel)
	_add_box(self, "WalkwayGuide", Vector3(0.045, 0.03, room_depth - 2.0), Vector3(0.0, 0.035, 0.25), _accent)

func _build_section_identity() -> void:
	var sign := Label3D.new()
	sign.name = "SectionSign"
	sign.text = section_title
	sign.position = Vector3(0.0, 2.95, -room_depth * 0.5 + 0.45)
	sign.font_size = 42
	sign.modulate = accent_color
	sign.outline_size = 6
	sign.pixel_size = 0.004
	add_child(sign)

func _build_equipment() -> void:
	match section_code:
		"LIFE_SUPPORT":
			for index in range(3):
				var x := -3.2 + float(index) * 3.2
				_add_box(self, "AtmosphereTank_%d" % index, Vector3(0.9, 2.2, 0.9), Vector3(x, 1.1, 2.4), _steel, true)
				_add_box(self, "TankStatus_%d" % index, Vector3(0.55, 0.08, 0.08), Vector3(x, 1.9, 1.92), _accent)
			_add_box(self, "OxygenManifold", Vector3(7.0, 0.3, 0.35), Vector3(0.0, 2.9, -0.5), _steel)
			_add_box(self, "PressurePipeLeft", Vector3(0.18, 2.2, 0.18), Vector3(-4.1, 2.0, -0.5), _accent)
			_add_box(self, "PressurePipeRight", Vector3(0.18, 2.2, 0.18), Vector3(4.1, 2.0, -0.5), _accent)
		"ENGINE":
			for index in range(2):
				var x := -2.8 + float(index) * 5.6
				_add_box(self, "EngineHousing_%d" % index, Vector3(2.0, 2.7, 2.4), Vector3(x, 1.35, 2.8), _dark, true)
				_add_box(self, "EngineCore_%d" % index, Vector3(1.15, 1.75, 1.5), Vector3(x, 1.45, 1.55), _accent)
			_add_box(self, "CoolantBridge", Vector3(7.5, 0.22, 0.25), Vector3(0.0, 3.0, 3.0), _steel)
		"MEDICAL":
			for index in range(2):
				var x := -2.4 + float(index) * 4.8
				_add_box(self, "MedBed_%d" % index, Vector3(1.8, 0.3, 3.2), Vector3(x, 0.72, 2.4), _steel)
				_add_box(self, "MedBedHead_%d" % index, Vector3(1.8, 0.55, 0.18), Vector3(x, 1.0, 0.75), _panel)
			_add_box(self, "MedicalStorage", Vector3(1.1, 1.8, 0.7), Vector3(-4.0, 0.9, -1.8), _hull, true)
			_add_box(self, "DiagnosticRack", Vector3(1.1, 1.8, 0.7), Vector3(4.0, 0.9, -1.8), _hull, true)
		"COMMUNICATIONS":
			for index in range(3):
				var x := -3.0 + float(index) * 3.0
				_add_box(self, "RelayRack_%d" % index, Vector3(1.15, 2.5, 0.8), Vector3(x, 1.25, 3.0), _hull, true)
				_add_box(self, "RelayScreen_%d" % index, Vector3(0.8, 0.7, 0.06), Vector3(x, 1.55, 2.56), _screen)
			_add_box(self, "SignalBus", Vector3(7.5, 0.16, 0.2), Vector3(0.0, 2.8, 0.2), _accent)
		"COMMAND":
			_add_box(self, "CommandTable", Vector3(5.8, 0.85, 2.4), Vector3(0.0, 0.55, 2.8), _dark, true)
			_add_box(self, "HoloDisplay", Vector3(4.8, 0.08, 1.8), Vector3(0.0, 1.05, 2.8), _accent)
			for index in range(3):
				var x := -5.0 + float(index) * 5.0
				_add_box(self, "CommandConsole_%d" % index, Vector3(1.5, 1.3, 0.7), Vector3(x, 0.65, -0.5), _hull, true)
		_:
			pass

func _build_station() -> void:
	var station := Node3D.new()
	station.name = "PrimaryRepairStation"
	station.position = Vector3(0.0, 0.0, 4.9)
	station.rotation.y = PI
	add_child(station)
	var body := _add_box(station, "ConsoleBase", Vector3(2.0, 1.15, 0.85), Vector3(0.0, 0.58, 0.0), _hull, true) as StaticBody3D
	body.add_to_group("interactable")
	body.add_to_group("repair_station")
	body.set_meta("interaction_title", section_title + " SYSTEM")
	body.set_meta("interaction_description", station_description)
	body.set_meta("interaction_kind", "station")
	body.set_meta("repair_progress", 0)
	body.set_meta("repair_step", 25)
	if not repair_task_id.is_empty():
		body.set_meta("repair_task_id", repair_task_id)
	_add_box(station, "ConsoleFoot", Vector3(2.15, 0.12, 0.92), Vector3(0.0, 0.08, 0.0), _dark)
	_add_box(station, "ConsoleScreen", Vector3(1.55, 0.72, 0.075), Vector3(0.0, 1.42, 0.43), _screen)
	_add_box(station, "ConsoleAccent", Vector3(1.6, 0.055, 0.09), Vector3(0.0, 1.82, 0.43), _accent)
	var label := Label3D.new()
	label.name = "StationLabel"
	label.text = section_title + " CONTROL"
	label.position = Vector3(0.0, 2.12, 0.0)
	label.font_size = 34
	label.modulate = accent_color
	label.outline_size = 6
	label.pixel_size = 0.004
	station.add_child(label)
	var glow := OmniLight3D.new()
	glow.name = "StationGlow"
	glow.position = Vector3(0.0, 1.45, 0.7)
	glow.light_color = accent_color
	glow.light_energy = 0.45
	glow.omni_range = 3.0
	glow.shadow_enabled = false
	station.add_child(glow)

func _build_lighting() -> void:
	for index in range(3):
		var light := OmniLight3D.new()
		light.name = "SectionLight_%d" % index
		light.position = Vector3(0.0, 3.0, -4.0 + float(index) * 4.5)
		light.light_color = accent_color
		light.light_energy = 0.28 if section_code == "CREW" else 0.48
		light.omni_range = 5.5
		light.shadow_enabled = false
		add_child(light)

func _build_command_viewport(half_width: float, half_depth: float) -> void:
	# Command Deck only: a wide, clear panoramic window in the rear wall that looks out on open space.
	var sill_height := 0.7
	var window_top := 3.3
	var pillar_width := 1.0
	var opening_width := room_width - pillar_width * 2.0
	var opening_height := window_top - sill_height
	var opening_center_y := (sill_height + window_top) * 0.5
	var wall_z := half_depth
	_add_box(self, "RearWallSill", Vector3(room_width, sill_height, 0.2), Vector3(0.0, sill_height * 0.5, wall_z), _hull, true)
	_add_box(self, "RearWallHeader", Vector3(room_width, 3.5 - window_top, 0.2), Vector3(0.0, (window_top + 3.5) * 0.5, wall_z), _hull, true)
	_add_box(self, "RearWallPortPillar", Vector3(pillar_width, opening_height, 0.2), Vector3(-(half_width - pillar_width * 0.5), opening_center_y, wall_z), _hull, true)
	_add_box(self, "RearWallStarboardPillar", Vector3(pillar_width, opening_height, 0.2), Vector3(half_width - pillar_width * 0.5, opening_center_y, wall_z), _hull, true)
	# Nearly invisible glass so the view stays clear; it still keeps the player inside the ship.
	var glass := _material(Color(0.55, 0.82, 0.95, 0.05), 0.0, 0.05)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_box(self, "ViewportGlass", Vector3(opening_width, opening_height, 0.06), Vector3(0.0, opening_center_y, wall_z), glass, true)
	_add_box(self, "ViewportLedge", Vector3(opening_width, 0.08, 0.5), Vector3(0.0, sill_height + 0.04, wall_z - 0.3), _steel)
	_add_box(self, "ViewportFrameTop", Vector3(opening_width, 0.06, 0.28), Vector3(0.0, window_top - 0.03, wall_z - 0.04), _accent)
	_add_box(self, "ViewportMullionPort", Vector3(0.12, opening_height, 0.12), Vector3(-opening_width / 6.0, opening_center_y, wall_z - 0.05), _steel)
	_add_box(self, "ViewportMullionStarboard", Vector3(0.12, opening_height, 0.12), Vector3(opening_width / 6.0, opening_center_y, wall_z - 0.05), _steel)
	var sunlight := OmniLight3D.new()
	sunlight.name = "SunlightSpill"
	sunlight.position = Vector3(-4.0, 2.8, wall_z - 1.0)
	sunlight.light_color = Color(1.0, 0.86, 0.58)
	sunlight.light_energy = 1.1
	sunlight.omni_range = 11.0
	sunlight.shadow_enabled = false
	add_child(sunlight)
	_build_space_backdrop(wall_z)


func _build_space_backdrop(wall_z: float) -> void:
	# Procedural and texture-free (no imported assets) so it stays light for Android.
	var backdrop := Node3D.new()
	backdrop.name = "SpaceBackdrop"
	backdrop.position = Vector3(0.0, 0.0, wall_z)
	add_child(backdrop)
	_build_backdrop_stars(backdrop)
	_build_backdrop_sun(backdrop)
	_build_backdrop_galaxies(backdrop)


func _build_backdrop_stars(parent: Node3D) -> void:
	var star_count := 320
	var rng := RandomNumberGenerator.new()
	rng.seed = 7007
	var quad := QuadMesh.new()
	quad.size = Vector2(0.8, 0.8)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.billboard_keep_scale = true
	material.vertex_color_use_as_albedo = true
	quad.material = material
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = star_count
	for index in range(star_count):
		var direction := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.25, 0.8), rng.randf_range(0.35, 1.0)).normalized()
		var star_scale := rng.randf_range(0.5, 1.4)
		multimesh.set_instance_transform(index, Transform3D(Basis().scaled(Vector3.ONE * star_scale), direction * rng.randf_range(150.0, 220.0)))
		var tint := rng.randf()
		multimesh.set_instance_color(index, Color(0.8 + 0.2 * tint, 0.85, 1.0 - 0.25 * tint))
	var stars := MultiMeshInstance3D.new()
	stars.name = "Stars"
	stars.multimesh = multimesh
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(stars)


func _build_backdrop_sun(parent: Node3D) -> void:
	var sun_position := Vector3(-7.0, 3.0, 75.0)
	var sun_material := StandardMaterial3D.new()
	sun_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sun_material.albedo_color = Color(1.0, 0.93, 0.68)
	var sphere := SphereMesh.new()
	sphere.radius = 4.5
	sphere.height = 9.0
	sphere.radial_segments = 24
	sphere.rings = 12
	var sun := MeshInstance3D.new()
	sun.name = "Sun"
	sun.mesh = sphere
	sun.material_override = sun_material
	sun.position = sun_position
	sun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sun)
	var corona := _make_glow_texture(Color(1.0, 0.82, 0.45, 0.55), Color(1.0, 0.55, 0.2, 0.0))
	_add_backdrop_sprite(parent, "SunCorona", corona, 40.0, sun_position + Vector3(0.0, 0.0, 2.0))
	var halo := _make_glow_texture(Color(1.0, 0.97, 0.8, 0.9), Color(1.0, 0.85, 0.5, 0.0))
	_add_backdrop_sprite(parent, "SunHalo", halo, 18.0, sun_position + Vector3(0.0, 0.0, 2.0))


func _build_backdrop_galaxies(parent: Node3D) -> void:
	var galaxy_a := _make_galaxy_texture(Color(1.0, 0.9, 0.7), Color(0.45, 0.6, 1.0), 2, 3.2, 0.6, 0.5, 11)
	_add_backdrop_sprite(parent, "GalaxyAndromeda", galaxy_a, 42.0, Vector3(10.0, 7.0, 120.0))
	var galaxy_b := _make_galaxy_texture(Color(1.0, 0.82, 0.9), Color(0.8, 0.5, 1.0), 2, 2.6, 0.35, -0.4, 23)
	_add_backdrop_sprite(parent, "GalaxyPurple", galaxy_b, 34.0, Vector3(-24.0, 12.0, 135.0))
	var galaxy_c := _make_galaxy_texture(Color(0.9, 1.0, 1.0), Color(0.4, 0.9, 1.0), 3, 3.8, 0.8, 1.1, 37)
	_add_backdrop_sprite(parent, "GalaxyCyan", galaxy_c, 26.0, Vector3(30.0, 16.0, 150.0))


func _add_backdrop_sprite(parent: Node3D, node_name: String, texture: Texture2D, sprite_size: float, sprite_position: Vector3) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_texture = texture
	var quad := QuadMesh.new()
	quad.size = Vector2(sprite_size, sprite_size)
	var sprite := MeshInstance3D.new()
	sprite.name = node_name
	sprite.mesh = quad
	sprite.material_override = material
	sprite.position = sprite_position
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sprite)
	return sprite


func _make_glow_texture(inner: Color, outer: Color) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	gradient.colors = PackedColorArray([inner, inner.lerp(outer, 0.55), outer])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.width = 128
	texture.height = 128
	return texture


func _make_galaxy_texture(core_color: Color, arm_color: Color, arm_count: int, twist: float, tilt: float, turn: float, seed_value: int) -> ImageTexture:
	var texture_size := 96
	var image := Image.create_empty(texture_size, texture_size, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var center := Vector2(texture_size, texture_size) * 0.5
	for y in range(texture_size):
		for x in range(texture_size):
			var offset := ((Vector2(x, y) - center) / (texture_size * 0.5)).rotated(turn)
			offset.y /= tilt
			var radius := offset.length()
			if radius >= 1.0:
				image.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
				continue
			var angle := atan2(offset.y, offset.x)
			var arms := pow(0.5 + 0.5 * cos(float(arm_count) * (angle - twist * log(radius + 0.05))), 3.0)
			var disc := pow(1.0 - radius, 1.6) * (0.2 + 0.8 * arms)
			var core := exp(-radius * radius * 18.0)
			var speckle := rng.randf() * 0.12 * (1.0 - radius)
			var alpha := clampf(disc + core + speckle, 0.0, 1.0)
			var color := arm_color.lerp(core_color, clampf(core * 1.4, 0.0, 1.0))
			image.set_pixel(x, y, Color(color.r, color.g, color.b, alpha))
	return ImageTexture.create_from_image(image)
