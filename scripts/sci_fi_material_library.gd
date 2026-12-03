extends RefCounted
class_name SciFiMaterialLibrary

# Reusable, texture-free materials for the AURORA-7 environment.
# Keep this library procedural and lightweight for Android rendering.

static func create_set() -> Dictionary:
	return {
		"hull": _surface(Color("#263746"), 0.72, 0.42),
		"steel": _surface(Color("#71818B"), 0.88, 0.3),
		"floor": _surface(Color("#111D27"), 0.68, 0.58),
		"floor_trim": _surface(Color("#284653"), 0.78, 0.34),
		"dark": _surface(Color("#080F16"), 0.42, 0.48),
		"panel": _surface(Color("#1A2935"), 0.62, 0.46),
		"panel_light": _surface(Color("#354B59"), 0.7, 0.38),
		"rubber": _surface(Color("#101418"), 0.05, 0.82),
		"screen": _emissive(Color("#061D29"), Color("#087A9C"), 0.85, 0.22),
		"cyan": _emissive(Color("#087D9C"), Color("#19CFF5"), 2.0, 0.22),
		"green": _emissive(Color("#087A50"), Color("#20F0A0"), 1.5, 0.25),
		"amber": _emissive(Color("#8A4312"), Color("#FF8A24"), 1.35, 0.28),
		"red": _emissive(Color("#7D1820"), Color("#FF344A"), 1.5, 0.3),
		"hazard": _surface(Color("#D58A22"), 0.35, 0.52),
		"glass": _glass()
	}


static func _surface(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


static func _emissive(color: Color, glow: Color, energy: float, roughness: float) -> StandardMaterial3D:
	var material := _surface(color, 0.25, roughness)
	material.emission_enabled = true
	material.emission = glow
	material.emission_energy_multiplier = energy
	return material


static func _glass() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.42, 0.52, 0.32)
	material.metallic = 0.35
	material.roughness = 0.12
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	return material
