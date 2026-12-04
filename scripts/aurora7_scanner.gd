extends Node
class_name Aurora7Scanner

const SCAN_RANGE: float = 10.0
const MIN_FORWARD_DOT: float = 0.70710678
const SAVE_PATH: String = "user://aurora7_investigation.cfg"

var _config := ConfigFile.new()
var _discoveries: Dictionary = {}


func _ready() -> void:
	_load_discoveries()


func scan(origin: Vector3, forward: Vector3, space_state: PhysicsDirectSpaceState3D, candidates: Array[Node]) -> Dictionary:
	# A station is included only when the player's existing interaction ray targets it.
	for station_candidate in candidates:
		if is_instance_valid(station_candidate) and station_candidate.is_in_group("repair_station"):
			var progress := clampi(int(station_candidate.get_meta("repair_progress", 0)), 0, 100)
			var station_title := str(station_candidate.get_meta("interaction_title", "SHIP SYSTEM"))
			var condition := "OPERATIONAL" if progress >= 100 else "DAMAGED"
			var repair_step := int(station_candidate.get_meta("repair_step", 25))
			var requirement := "NO REPAIR REQUIRED" if progress >= 100 else "REPAIR CYCLE: +%d%%" % repair_step
			return {
				"type": "diagnostic",
				"message": "%s\n%s // INTEGRITY %d%% // %s" % [station_title, condition, progress, requirement],
				"entry": {}
			}

	var direction := forward.normalized()
	if direction.is_zero_approx():
		return {"type": "none", "message": "NO SCAN TARGET", "entry": {}}

	var best_known: Dictionary = {}
	for clue_candidate in candidates:
		if not is_instance_valid(clue_candidate) or not clue_candidate.is_in_group("scan_clue"):
			continue
		if not (clue_candidate is Node3D):
			continue
		var clue_node := clue_candidate as Node3D
		var scan_id := str(clue_candidate.get_meta("scan_id", "")).strip_edges()
		var title := str(clue_candidate.get_meta("scan_title", "")).strip_edges()
		var description := str(clue_candidate.get_meta("scan_description", "")).strip_edges()
		var category := str(clue_candidate.get_meta("scan_category", "CLUE")).strip_edges()
		if scan_id.is_empty() or title.is_empty() or description.is_empty():
			continue
		if not _is_in_scan_cone(origin, direction, clue_node.global_position):
			continue
		if not _has_line_of_sight(origin, clue_node, space_state):
			continue

		var entry := {
			"id": scan_id,
			"title": title,
			"description": description,
			"category": category
		}
		if has_discovery(scan_id):
			if best_known.is_empty():
				best_known = entry
			continue

		save_discovery(entry)
		return {
			"type": "new_discovery",
			"message": "NEW %s DISCOVERED\n%s" % [category.to_upper(), title],
			"entry": entry
		}

	if not best_known.is_empty():
		return {
			"type": "known_discovery",
			"message": "RECORDED: %s" % str(best_known.get("title", "UNKNOWN")),
			"entry": best_known
		}
	return {"type": "none", "message": "NO SCANNABLE SIGNATURE", "entry": {}}


func get_discoveries() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var ids: Array = _discoveries.keys()
	ids.sort()
	for scan_id in ids:
		var stored: Dictionary = _discoveries[scan_id]
		result.append(stored.duplicate(true))
	return result


func has_discovery(scan_id: String) -> bool:
	return _discoveries.has(scan_id)


func save_discovery(entry: Dictionary) -> void:
	var scan_id := str(entry.get("id", "")).strip_edges()
	var title := str(entry.get("title", "")).strip_edges()
	var description := str(entry.get("description", "")).strip_edges()
	if scan_id.is_empty() or title.is_empty() or description.is_empty() or has_discovery(scan_id):
		return
	var stored := {
		"id": scan_id,
		"title": title,
		"description": description,
		"category": str(entry.get("category", "CLUE"))
	}
	_discoveries[scan_id] = stored
	_config.set_value("discoveries", scan_id, stored)
	var error := _config.save(SAVE_PATH)
	if error != OK:
		push_warning("AURORA-7 investigation log could not be saved: %s" % error_string(error))


func _load_discoveries() -> void:
	_discoveries.clear()
	_config = ConfigFile.new()
	if _config.load(SAVE_PATH) != OK:
		return
	if not _config.has_section("discoveries"):
		return
	for key in _config.get_section_keys("discoveries"):
		var value: Variant = _config.get_value("discoveries", key, {})
		if not (value is Dictionary):
			continue
		var entry: Dictionary = value
		var scan_id := str(entry.get("id", key)).strip_edges()
		var title := str(entry.get("title", "")).strip_edges()
		var description := str(entry.get("description", "")).strip_edges()
		if scan_id.is_empty() or title.is_empty() or description.is_empty():
			continue
		_discoveries[scan_id] = {
			"id": scan_id,
			"title": title,
			"description": description,
			"category": str(entry.get("category", "CLUE"))
		}


func _is_in_scan_cone(origin: Vector3, direction: Vector3, target: Vector3) -> bool:
	var offset := target - origin
	var distance := offset.length()
	if distance <= 0.05 or distance > SCAN_RANGE:
		return false
	return direction.dot(offset / distance) >= MIN_FORWARD_DOT


func _has_line_of_sight(origin: Vector3, candidate: Node3D, space_state: PhysicsDirectSpaceState3D) -> bool:
	var target := candidate
	var query := PhysicsRayQueryParameters3D.create(origin, target.global_position)
	query.collision_mask = 1
	var exclusions: Array[RID] = []
	var scanner_owner := get_parent()
	if scanner_owner is CollisionObject3D:
		exclusions.append(scanner_owner.get_rid())
	if candidate is CollisionObject3D:
		exclusions.append(candidate.get_rid())
	query.exclude = exclusions
	var hit := space_state.intersect_ray(query)
	return hit.is_empty()
