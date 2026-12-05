extends Control

signal task_completed(task_id: String)

const TASKS: Dictionary = {
	"electrical_junction": {
		"title": "ELECTRICAL JUNCTION // MANUAL REPAIR",
		"instruction": "Match each wire's shape and color tag to the same tag beside a port. Correct connections stay locked when you make a mistake.",
		"wiring": {
			"BUS A": "PORT 03",
			"BUS B": "PORT 01",
			"AUX": "PORT 04",
			"RETURN": "PORT 02"
		}
	}
}

const WIRE_MARKERS: Dictionary = {
	"BUS A": "▲ AMBER",
	"BUS B": "■ CYAN",
	"AUX": "● GREEN",
	"RETURN": "◆ WHITE"
}

const PORT_MARKERS: Dictionary = {
	"PORT 01": "■ CYAN",
	"PORT 02": "◆ WHITE",
	"PORT 03": "▲ AMBER",
	"PORT 04": "● GREEN"
}

var _active_task_id: String = ""
var _selected_source: String = ""
var _completed_connections: Dictionary = {}
var _source_buttons: Dictionary = {}
var _destination_buttons: Dictionary = {}
var _status_label: Label
var _progress_label: Label
var _heading_label: Label
var _instruction_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()


func open_task(task_id: String) -> void:
	if not TASKS.has(task_id):
		push_warning("Unknown repair task: %s" % task_id)
		return
	_active_task_id = task_id
	_selected_source = ""
	_heading_label.text = str(TASKS[task_id]["title"])
	_instruction_label.text = str(TASKS[task_id]["instruction"])
	if not _completed_connections.has(task_id):
		_completed_connections[task_id] = []
	_refresh_buttons()
	visible = true
	get_tree().paused = true


func close_task() -> void:
	visible = false
	_selected_source = ""
	get_tree().paused = false


func _build_ui() -> void:
	var dimmer := ColorRect.new()
	dimmer.name = "RepairTaskBackdrop"
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.005, 0.012, 0.022, 0.92)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dimmer)

	var panel := PanelContainer.new()
	panel.name = "RepairTaskPanel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-360.0, -285.0)
	panel.custom_minimum_size = Vector2(720.0, 570.0)
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	_heading_label = Label.new()
	_heading_label.text = "REPAIR TASK"
	_heading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading_label.add_theme_color_override("font_color", Color("#65E7F5"))
	_heading_label.add_theme_font_size_override("font_size", 23)
	content.add_child(_heading_label)

	_instruction_label = Label.new()
	_instruction_label.text = "Follow the repair instructions."
	_instruction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_instruction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_instruction_label.add_theme_color_override("font_color", Color("#B9C9D4"))
	content.add_child(_instruction_label)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)

	var source_column := VBoxContainer.new()
	source_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	source_column.add_theme_constant_override("separation", 8)
	columns.add_child(source_column)
	var source_heading := Label.new()
	source_heading.text = "DAMAGED WIRES"
	source_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	source_heading.add_theme_color_override("font_color", Color("#F0B45A"))
	source_column.add_child(source_heading)

	var destination_column := VBoxContainer.new()
	destination_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	destination_column.add_theme_constant_override("separation", 8)
	columns.add_child(destination_column)
	var destination_heading := Label.new()
	destination_heading.text = "JUNCTION PORTS"
	destination_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	destination_heading.add_theme_color_override("font_color", Color("#65E7F5"))
	destination_column.add_child(destination_heading)

	for source in ["BUS A", "BUS B", "AUX", "RETURN"]:
		var source_button := Button.new()
		source_button.text = "%s  %s  [SELECT]" % [source, WIRE_MARKERS[source]]
		source_button.custom_minimum_size = Vector2(280.0, 58.0)
		source_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		source_button.pressed.connect(_select_source.bind(source))
		source_column.add_child(source_button)
		_source_buttons[source] = source_button

	for port in ["PORT 01", "PORT 02", "PORT 03", "PORT 04"]:
		var destination_button := Button.new()
		destination_button.text = "%s  %s" % [port, PORT_MARKERS[port]]
		destination_button.custom_minimum_size = Vector2(280.0, 58.0)
		destination_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		destination_button.pressed.connect(_select_destination.bind(port))
		destination_column.add_child(destination_button)
		_destination_buttons[port] = destination_button

	_status_label = Label.new()
	_status_label.text = "DIAGNOSTIC: FOUR CIRCUITS DISCONNECTED"
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", Color("#F0B45A"))
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_status_label)

	_progress_label = Label.new()
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.add_theme_color_override("font_color", Color("#8EA5B5"))
	content.add_child(_progress_label)

	var exit_button := Button.new()
	exit_button.text = "CLOSE REPAIR PANEL"
	exit_button.custom_minimum_size = Vector2(0.0, 48.0)
	exit_button.pressed.connect(close_task)
	content.add_child(exit_button)


func _select_source(source: String) -> void:
	if _active_task_id.is_empty():
		return
	var completed: Array = _completed_connections.get(_active_task_id, [])
	if completed.has(source):
		return
	_selected_source = source
	_status_label.text = "SELECTED: %s — NOW CHOOSE THE MATCHING PORT" % source
	_refresh_buttons()


func _select_destination(port: String) -> void:
	if _active_task_id.is_empty():
		return
	if _selected_source.is_empty():
		_status_label.text = "SELECT A DAMAGED WIRE FIRST."
		return

	var wiring: Dictionary = TASKS[_active_task_id]["wiring"]
	if str(wiring.get(_selected_source, "")) == port:
		var completed: Array = _completed_connections.get(_active_task_id, [])
		completed.append(_selected_source)
		_completed_connections[_active_task_id] = completed
		_status_label.text = "CONNECTION LOCKED: %s → %s" % [_selected_source, port]
		_selected_source = ""
		_refresh_buttons()
		if completed.size() == wiring.size():
			_status_label.text = "ALL CIRCUITS STABLE // ELECTRICAL REPAIR COMPLETE"
			task_completed.emit(_active_task_id)
	else:
		_status_label.text = "MISMATCH: %s DOES NOT ROUTE TO %s. TRY AGAIN." % [_selected_source, port]
		_selected_source = ""
		_refresh_buttons()


func _refresh_buttons() -> void:
	if _active_task_id.is_empty():
		return
	var wiring: Dictionary = TASKS[_active_task_id]["wiring"]
	var completed: Array = _completed_connections.get(_active_task_id, [])
	for source in wiring.keys():
		var source_button := _source_buttons[source] as Button
		var source_connected: bool = completed.has(source)
		source_button.disabled = source_connected
		if source_connected:
			source_button.text = "%s  %s  [CONNECTED]" % [source, WIRE_MARKERS[source]]
		elif source == _selected_source:
			source_button.text = "%s  %s  [SELECTED]" % [source, WIRE_MARKERS[source]]
		else:
			source_button.text = "%s  %s  [SELECT]" % [source, WIRE_MARKERS[source]]

	for port in _destination_buttons.keys():
		var destination_button := _destination_buttons[port] as Button
		var port_connected: bool = false
		for source in completed:
			if str(wiring[source]) == str(port):
				port_connected = true
				break
		destination_button.disabled = port_connected
		destination_button.text = "%s  %s  [LOCKED]" % [port, PORT_MARKERS[port]] if port_connected else "%s  %s" % [port, PORT_MARKERS[port]]

	_progress_label.text = "CIRCUITS CONNECTED: %d / %d" % [completed.size(), wiring.size()]
