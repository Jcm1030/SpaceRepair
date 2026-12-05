extends Node3D

@export var left_panel_path: NodePath = ^"LeftPanel"
@export var right_panel_path: NodePath = ^"RightPanel"
@export var initially_open: bool = true
@export var open_offset: float = 2.0
@export var closed_offset: float = 0.69

var is_open: bool = true
var _left_panel: StaticBody3D
var _right_panel: StaticBody3D
var _motion: Tween


func _ready() -> void:
	_left_panel = get_node_or_null(left_panel_path) as StaticBody3D
	_right_panel = get_node_or_null(right_panel_path) as StaticBody3D
	if _left_panel == null or _right_panel == null:
		push_error("SlidingBulkhead requires LeftPanel and RightPanel StaticBody3D children.")
		return
	set_open(initially_open, false)


func toggle_door() -> void:
	set_open(not is_open)


func set_open(open_state: bool, animate: bool = true) -> void:
	if _left_panel == null or _right_panel == null:
		return
	is_open = open_state
	if _motion != null and _motion.is_running():
		_motion.kill()
	var left_target := -open_offset if is_open else -closed_offset
	var right_target := open_offset if is_open else closed_offset
	if not animate:
		_left_panel.position.x = left_target
		_right_panel.position.x = right_target
		return
	_motion = create_tween()
	_motion.set_parallel(true)
	_motion.set_trans(Tween.TRANS_CUBIC)
	_motion.set_ease(Tween.EASE_IN_OUT)
	_motion.tween_property(_left_panel, "position:x", left_target, 0.7)
	_motion.tween_property(_right_panel, "position:x", right_target, 0.7)
