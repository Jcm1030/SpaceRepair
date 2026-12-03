extends Node3D

const SETTINGS_PATH := "user://space_repair.cfg"
const DEFAULT_LOOK_SENSITIVITY := 0.006

@onready var menu_camera: Camera3D = $Camera3D

var settings_layer: Control
var master_volume_slider: HSlider
var sensitivity_slider: HSlider
var volume_value_label: Label
var sensitivity_value_label: Label


func _ready() -> void:
	menu_camera.current = true
	menu_camera.position = Vector3(7.2, 5.2, 10.5)
	menu_camera.look_at(Vector3(0.0, 1.25, -1.0), Vector3.UP)
	_build_menu_ui()


func _build_menu_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "MenuUI"
	add_child(canvas)

	var screen := Control.new()
	screen.name = "Screen"
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(screen)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.005, 0.012, 0.022, 0.28)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(shade)

	var left_panel := PanelContainer.new()
	left_panel.name = "MenuPanel"
	left_panel.anchor_left = 0.0
	left_panel.anchor_top = 0.0
	left_panel.anchor_right = 0.0
	left_panel.anchor_bottom = 1.0
	left_panel.offset_right = 430.0
	left_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.055, 0.085, 0.96), Color(0.20, 0.38, 0.48, 0.8), 1))
	screen.add_child(left_panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 38)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 34)
	left_panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	var brand_row := HBoxContainer.new()
	brand_row.add_theme_constant_override("separation", 14)
	content.add_child(brand_row)

	var emblem := Label.new()
	emblem.text = "⬡"
	emblem.add_theme_color_override("font_color", Color("#36D6F2"))
	emblem.add_theme_font_size_override("font_size", 54)
	emblem.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	brand_row.add_child(emblem)

	var brand_text := VBoxContainer.new()
	brand_text.add_theme_constant_override("separation", 0)
	brand_row.add_child(brand_text)

	var title := Label.new()
	title.text = "SPACE REPAIR"
	title.add_theme_color_override("font_color", Color("#E8F0F5"))
	title.add_theme_font_size_override("font_size", 29)
	brand_text.add_child(title)

	var descriptor := Label.new()
	descriptor.text = "VESSEL DIAGNOSTICS // EVA MAINTENANCE"
	descriptor.add_theme_color_override("font_color", Color("#8EA5B5"))
	descriptor.add_theme_font_size_override("font_size", 9)
	brand_text.add_child(descriptor)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 1)
	divider.color = Color(0.28, 0.48, 0.58, 0.65)
	content.add_child(divider)

	var status := Label.new()
	status.text = "ENGINEERING DECK  /  ACCESS TERMINAL"
	status.add_theme_color_override("font_color", Color("#FFB547"))
	status.add_theme_font_size_override("font_size", 11)
	content.add_child(status)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(spacer)

	_add_menu_button(content, "PLAY", "01", Color("#36D6F2"), _on_play_pressed)
	_add_menu_button(content, "SETTINGS", "02", Color("#647482"), _on_settings_pressed)
	_add_menu_button(content, "EXIT", "03", Color("#647482"), _on_exit_pressed)

	var footer_spacer := Control.new()
	footer_spacer.custom_minimum_size = Vector2(0, 20)
	content.add_child(footer_spacer)

	var footer := Label.new()
	footer.text = "BUILD 0.6  //  DECK-01"
	footer.add_theme_color_override("font_color", Color("#647482"))
	footer.add_theme_font_size_override("font_size", 10)
	content.add_child(footer)

	_build_telemetry(screen)
	_build_settings_panel(screen)


func _panel_style(fill: Color, border: Color, border_width: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.corner_radius_bottom_left = 3
	style.corner_radius_bottom_right = 3
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _add_menu_button(parent: VBoxContainer, caption: String, number: String, accent: Color, callback: Callable) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 62)
	row.add_theme_constant_override("separation", 0)
	parent.add_child(row)

	var stripe := ColorRect.new()
	stripe.custom_minimum_size = Vector2(4, 0)
	stripe.color = accent
	row.add_child(stripe)

	var button := Button.new()
	button.text = "   %s     /     %s     ›" % [number, caption]
	button.custom_minimum_size = Vector2(0, 62)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("#E8F0F5"))
	button.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	button.add_theme_color_override("font_pressed_color", Color("#36D6F2"))
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.15, 0.21, 0.82), Color(0.25, 0.38, 0.47, 0.7), 1))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.10, 0.22, 0.29, 0.98), accent, 1))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.05, 0.24, 0.31, 1.0), accent, 2))
	button.pressed.connect(callback)
	row.add_child(button)


func _build_telemetry(parent: Control) -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_top = 1.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -350.0
	panel.offset_top = -104.0
	panel.offset_right = -28.0
	panel.offset_bottom = -26.0
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.015, 0.035, 0.055, 0.88), Color(0.28, 0.42, 0.50, 0.8), 1))
	parent.add_child(panel)

	var telemetry := VBoxContainer.new()
	telemetry.add_theme_constant_override("separation", 5)
	panel.add_child(telemetry)

	var heading := Label.new()
	heading.text = "VESSEL TELEMETRY"
	heading.add_theme_color_override("font_color", Color("#36D6F2"))
	heading.add_theme_font_size_override("font_size", 11)
	telemetry.add_child(heading)

	var details := Label.new()
	details.text = "SYS.STATUS: CRITICAL\nDECK-01 POWER: 12%\nO₂: RESERVE"
	details.add_theme_color_override("font_color", Color("#E8F0F5"))
	details.add_theme_font_size_override("font_size", 12)
	telemetry.add_child(details)


func _build_settings_panel(parent: Control) -> void:
	settings_layer = PanelContainer.new()
	settings_layer.name = "SettingsPanel"
	settings_layer.anchor_left = 0.5
	settings_layer.anchor_top = 0.5
	settings_layer.anchor_right = 0.5
	settings_layer.anchor_bottom = 0.5
	settings_layer.offset_left = -205.0
	settings_layer.offset_top = -185.0
	settings_layer.offset_right = 205.0
	settings_layer.offset_bottom = 185.0
	settings_layer.visible = false
	settings_layer.add_theme_stylebox_override("panel", _panel_style(Color("#0B1A28"), Color("#36D6F2"), 1))
	parent.add_child(settings_layer)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	settings_layer.add_child(box)

	var heading := Label.new()
	heading.text = "SYSTEM SETTINGS"
	heading.add_theme_color_override("font_color", Color("#E8F0F5"))
	heading.add_theme_font_size_override("font_size", 22)
	box.add_child(heading)

	var volume_label := Label.new()
	volume_label.text = "MASTER VOLUME"
	volume_label.add_theme_color_override("font_color", Color("#8EA5B5"))
	volume_label.add_theme_font_size_override("font_size", 11)
	box.add_child(volume_label)

	master_volume_slider = HSlider.new()
	master_volume_slider.min_value = 0.0
	master_volume_slider.max_value = 1.0
	master_volume_slider.step = 0.05
	master_volume_slider.value = _load_setting("master_volume", 0.8)
	master_volume_slider.value_changed.connect(_on_volume_changed)
	box.add_child(master_volume_slider)
	_on_volume_changed(master_volume_slider.value)

	volume_value_label = Label.new()
	box.add_child(volume_value_label)
	_update_volume_label(master_volume_slider.value)

	var sensitivity_label := Label.new()
	sensitivity_label.text = "LOOK SENSITIVITY"
	sensitivity_label.add_theme_color_override("font_color", Color("#8EA5B5"))
	sensitivity_label.add_theme_font_size_override("font_size", 11)
	box.add_child(sensitivity_label)

	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.002
	sensitivity_slider.max_value = 0.012
	sensitivity_slider.step = 0.001
	sensitivity_slider.value = _load_setting("look_sensitivity", DEFAULT_LOOK_SENSITIVITY)
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	box.add_child(sensitivity_slider)

	sensitivity_value_label = Label.new()
	box.add_child(sensitivity_value_label)
	_update_sensitivity_label(sensitivity_slider.value)

	var back_button := Button.new()
	back_button.text = "BACK TO MENU"
	back_button.custom_minimum_size = Vector2(0, 48)
	back_button.pressed.connect(func() -> void: settings_layer.visible = false)
	box.add_child(back_button)


func _load_setting(key: String, fallback: float) -> float:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		return float(config.get_value("settings", key, fallback))
	return fallback


func _save_setting(key: String, value: float) -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("settings", key, value)
	config.save(SETTINGS_PATH)


func _on_volume_changed(value: float) -> void:
	var bus_index := AudioServer.get_bus_index("Master")
	if bus_index >= 0:
		AudioServer.set_bus_volume_linear(bus_index, value)
	_save_setting("master_volume", value)
	_update_volume_label(value)


func _on_sensitivity_changed(value: float) -> void:
	_save_setting("look_sensitivity", value)
	_update_sensitivity_label(value)


func _update_volume_label(value: float) -> void:
	if is_instance_valid(volume_value_label):
		volume_value_label.text = "OUTPUT: %d%%" % roundi(value * 100.0)


func _update_sensitivity_label(value: float) -> void:
	if is_instance_valid(sensitivity_value_label):
		sensitivity_value_label.text = "INPUT RESPONSE: %.3f" % value


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_settings_pressed() -> void:
	settings_layer.visible = true


func _on_exit_pressed() -> void:
	get_tree().quit()
