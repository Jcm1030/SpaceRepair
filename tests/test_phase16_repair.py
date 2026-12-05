from pathlib import Path
import unittest

ROOT = Path(__file__).parents[1]


class HandsOnRepairTests(unittest.TestCase):
    def test_wiring_task_has_four_explicit_wire_to_port_matches(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('"BUS A": "PORT 03"', script)
        self.assertIn('"BUS B": "PORT 01"', script)
        self.assertIn('"AUX": "PORT 04"', script)
        self.assertIn('"RETURN": "PORT 02"', script)

    def test_wires_and_ports_have_matching_visual_identifiers(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('"BUS A": "▲ AMBER"', script)
        self.assertIn('"BUS B": "■ CYAN"', script)
        self.assertIn('"AUX": "● GREEN"', script)
        self.assertIn('"RETURN": "◆ WHITE"', script)
        self.assertIn('WIRE_MARKERS[source]', script)
        self.assertIn('PORT_MARKERS[port]', script)

    def test_task_copy_comes_from_task_configuration(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('var _heading_label: Label', script)
        self.assertIn('var _instruction_label: Label', script)
        self.assertIn('_heading_label.text = str(TASKS[task_id]["title"])', script)
        self.assertIn('_instruction_label.text = str(TASKS[task_id]["instruction"])', script)

    def test_connection_state_variables_are_unambiguous(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('var source_connected: bool', script)
        self.assertIn('var port_connected: bool', script)

    def test_correct_connections_are_retained_and_completion_is_signalled(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('var _completed_connections: Dictionary = {}', script)
        self.assertIn('completed.append(_selected_source)', script)
        self.assertIn('task_completed.emit(_active_task_id)', script)
        self.assertIn('func _select_destination', script)

    def test_mobile_controls_pause_and_resume_the_game(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('custom_minimum_size = Vector2(280.0, 58.0)', script)
        self.assertIn('get_tree().paused = true', script)
        self.assertIn('get_tree().paused = false', script)
        self.assertIn('func close_task', script)

    def test_mistake_does_not_clear_existing_correct_matches(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        wrong_match = script.split('else:\n\t\t_status_label.text = "MISMATCH:', 1)[1]
        self.assertIn('_selected_source = ""', wrong_match)
        self.assertNotIn('_completed_connections[_active_task_id] = []', wrong_match)


if __name__ == "__main__":
    unittest.main()
