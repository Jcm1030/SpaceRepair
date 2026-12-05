from pathlib import Path
import re
import unittest

ROOT = Path(__file__).parents[1]


class ShipLayoutTests(unittest.TestCase):
    def test_ship_has_a_long_central_corridor_with_side_room_branches(self):
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        self.assertIn("MainShipCorridorFloor", deck)
        self.assertIn("_build_corridor_wall(-1.0", deck)
        self.assertIn("_build_corridor_wall(1.0", deck)
        self.assertIn("CORRIDOR_END := 82.0", deck)

    def test_crew_quarters_is_moved_to_port_side_wing(self):
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        self.assertIn('crew_quarters.position = Vector3(-10.35, 0.0, CREW_Z)', deck)
        self.assertIn("crew_quarters.rotation.y = -PI / 2.0", deck)

    def test_life_support_and_engine_are_separate_rooms(self):
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        self.assertIn('LIFE_SUPPORT_SCENE', deck)
        self.assertIn('ENGINE_SCENE', deck)
        self.assertIn('life_support_room.position = Vector3(10.7, 0.0, LIFE_SUPPORT_Z)', deck)
        self.assertIn('engine_room.position = Vector3(-10.7, 0.0, ENGINE_Z)', deck)

    def test_medical_comms_and_command_have_dedicated_scenes(self):
        for filename in ["medical_bay.tscn", "communications_room.tscn", "command_deck.tscn"]:
            self.assertTrue((ROOT / "scenes" / filename).exists())
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        for key in ["MEDICAL_SCENE", "COMMUNICATIONS_SCENE", "COMMAND_SCENE"]:
            self.assertIn(key, deck)

    def test_life_support_repair_is_assigned_to_its_own_room(self):
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        section = (ROOT / "scripts" / "ship_section.gd").read_text()
        stations = deck.split("func _build_repair_stations() -> void:", 1)[1].split("func _build_tool_cabinet()", 1)[0]
        self.assertNotIn('"LifeSupportStation"', stations)
        self.assertNotIn('"EngineStation"', stations)
        self.assertIn('repair_task_id = "life_support_pressure"', (ROOT / "scenes" / "life_support_room.tscn").read_text())
        self.assertIn('body.set_meta("repair_task_id", repair_task_id)', section)

    def test_room_script_builds_separate_shells_and_system_specific_equipment(self):
        section = (ROOT / "scripts" / "ship_section.gd").read_text()
        self.assertIn('func _build_shell() -> void:', section)
        for code in ["LIFE_SUPPORT", "ENGINE", "MEDICAL", "COMMUNICATIONS", "COMMAND"]:
            self.assertIn('"' + code + '"', section)

    def test_all_section_doors_have_interactable_controls(self):
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        self.assertIn('control.add_to_group("interactable")', deck)
        self.assertIn('control.set_meta("interaction_kind", "door_control")', deck)
        self.assertIn('control.set_meta("door_controller", controller)', deck)

    def test_maintenance_corridor_builder_is_declared_once_without_recursive_wrapper(self):
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        self.assertEqual(deck.count("func _build_maintenance_corridor() -> void:"), 1)
        self.assertNotIn("func _build_ship_layout() -> void:", deck)


    def test_room_scene_colors_include_explicit_alpha_for_tscn_parser(self):
        for filename in ["life_support_room.tscn", "medical_bay.tscn", "engine_room.tscn", "communications_room.tscn", "command_deck.tscn"]:
            scene = (ROOT / "scenes" / filename).read_text()
            match = re.search(r"^accent_color = Color\\(([^)]*)\\)$", scene, re.MULTILINE)
            self.assertIsNotNone(match, filename)
            self.assertEqual(len(match.group(1).split(",")), 4, filename)


if __name__ == "__main__":
    unittest.main()
