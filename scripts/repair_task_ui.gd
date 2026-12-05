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
	},
	"life_support_pressure": {
		"title": "LIFE SUPPORT // PRESSURE REGULATION",
		"instruction": "Restore oxygen flow in the correct order. Rotate each valve to the requested position, then lock it in.",
		"type": "valve_sequence",
		"steps": [
			{"valve": "BYPASS ISOLATION", "position": "CLOSED", "index": 0, "initial_index": 2},
			{"valve": "OXYGEN INTAKE", "position": "OPEN", "index": 2, "initial_index": 0},
			{"valve": "PRESSURE REGULATOR", "position": "HALF", "index": 1, "initial_index": 2},
			{"valve": "DISTRIBUTION", "position": "OPEN", "index": 2, "initial_index": 0}
		]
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

const VALVE_POSITIONS: Array[String] = ["CLOSED", "HALF", "OPEN"]

var _active_task_id: String = ""
var _selected_source: String = ""
var _completed_connections: Dictionary = {}
var _source_buttons: Dictionary = {}
var _destination_buttons: Dictionary = {}
var _status_label: Label
var _progress_label: Label
var _heading_label: Label
var _instruction_label: Label
var _wire_columns: HBoxContainer
var _valve_panel: VBoxContainer
var _valve_name_label: Label
var _valve_position_button: Button
var _valve_confirm_button: Button
var _valve_position_index: int = 0
var _completed_valve_steps: Dictionary = {}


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
	var task_type := str(TASKS[task_id].get("type", "wiring"))
	_wire_columns.visible = task_type == "wiring"
	_valve_panel.visible = task_type == "valve_sequence"
	if task_type == "valve_sequence":
		if not _completed_valve_steps.has(task_id):
			_completed_valve_steps[task_id] = 0
		var valve_steps: Array = TASKS[task_id]["steps"]
		var valve_step_index := int(_completed_valve_steps.get(task_id, 0))
		_valve_position_index = int(valve_steps[valve_step_index].get("initial_index", 0)) if valve_step_index < valve_steps.size() else 0
		_status_label.text = "DIAGNOSTIC: OXYGEN PRESSURE UNSTABLE"
		_refresh_valve_task()
	else:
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
	columns.name = "WireMatchingColumns"
	columns.add_theme_constant_override("separation", 18)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	_wire_columns = columns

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

	var valve_panel := VBoxContainer.new()
	valve_panel.name = "ValveSequencePanel"
	valve_panel.visible = false
	valve_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	valve_panel.add_theme_constant_override("separation", 16)
	content.add_child(valve_panel)
	_valve_panel = valve_panel

	_valve_name_label = Label.new()
	_valve_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_valve_name_label.add_theme_font_size_override("font_size", 21)
	_valve_name_label.add_theme_color_override("font_color", Color("#65E7F5"))
	valve_panel.add_child(_valve_name_label)

	var valve_help := Label.new()
	valve_help.text = "Tap ROTATE VALVE to cycle CLOSED → HALF → OPEN. Confirm the requested setting before moving to the next valve."
	valve_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	valve_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	valve_help.add_theme_color_override("font_color", Color("#B9C9D4"))
	valve_panel.add_child(valve_help)

	_valve_position_button = Button.new()
	_valve_position_button.text = "ROTATE VALVE: CLOSED"
	_valve_position_button.custom_minimum_size = Vector2(0.0, 76.0)
	_valve_position_button.pressed.connect(_cycle_valve_position)
	valve_panel.add_child(_valve_position_button)

	_valve_confirm_button = Button.new()
	_valve_confirm_button.text = "LOCK VALVE POSITION"
	_valve_confirm_button.custom_minimum_size = Vector2(0.0, 64.0)
	_valve_confirm_button.pressed.connect(_confirm_valve_position)
	valve_panel.add_child(_valve_confirm_button)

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


func _refresh_valve_task() -> void:
	var steps: Array = TASKS[_active_task_id]["steps"]
	var completed_count := int(_completed_valve_steps.get(_active_task_id, 0))
	if completed_count >= steps.size():
		_valve_name_label.text = "PRESSURE SYSTEM STABILIZED"
		_valve_position_button.disabled = true
		_valve_confirm_button.disabled = true
		_progress_label.text = "VALVES CONFIGURED: %d / %d" % [completed_count, steps.size()]
		return

	var step: Dictionary = steps[completed_count]
	_valve_name_label.text = "STEP %d / %d — %s" % [completed_count + 1, steps.size(), str(step["valve"])]
	_valve_position_button.text = "ROTATE VALVE: %s" % VALVE_POSITIONS[_valve_position_index]
	_valve_position_button.disabled = false
	_valve_confirm_button.disabled = false
	_progress_label.text = "VALVES CONFIGURED: %d / %d" % [completed_count, steps.size()]


func _cycle_valve_position() -> void:
	if _active_task_id.is_empty():
		return
	if str(TASKS[_active_task_id].get("type", "")) != "valve_sequence":
		return
	var steps: Array = TASKS[_active_task_id]["steps"]
	var completed_count := int(_completed_valve_steps.get(_active_task_id, 0))
	if completed_count >= steps.size():
		return
	_valve_position_index = (_valve_position_index + 1) % VALVE_POSITIONS.size()
	_valve_position_button.text = "ROTATE VALVE: %s" % VALVE_POSITIONS[_valve_position_index]


func _confirm_valve_position() -> void:
	if _active_task_id.is_empty():
		return
	var steps: Array = TASKS[_active_task_id]["steps"]
	var completed_count := int(_completed_valve_steps.get(_active_task_id, 0))
	if completed_count >= steps.size():
		return
	var step: Dictionary = steps[completed_count]
	var expected_index := int(step["index"])
	if _valve_position_index != expected_index:
		_status_label.text = "PRESSURE WARNING: %s MUST BE %s. ADJUST AND RETRY." % [str(step["valve"]), str(step["position"])]
		return

	completed_count += 1
	_completed_valve_steps[_active_task_id] = completed_count
	_status_label.text = "%s VALVE LOCKED AT %s." % [str(step["valve"]), str(step["position"])]
	if completed_count < steps.size():
		_valve_position_index = int(steps[completed_count].get("initial_index", 0))
	_refresh_valve_task()
	if completed_count == steps.size():
		_status_label.text = "OXYGEN PRESSURE STABLE // LIFE SUPPORT RESTORED"
		task_completed.emit(_active_task_id)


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
