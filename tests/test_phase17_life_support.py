from pathlib import Path
import unittest

ROOT = Path(__file__).parents[1]


class LifeSupportPressureRepairTests(unittest.TestCase):
    def test_life_support_task_has_four_ordered_valve_steps(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('"life_support_pressure":', script)
        self.assertIn('"type": "valve_sequence"', script)
        self.assertIn('"valve": "BYPASS ISOLATION", "position": "CLOSED", "index": 0, "initial_index": 2', script)
        self.assertIn('"valve": "OXYGEN INTAKE", "position": "OPEN", "index": 2', script)
        self.assertIn('"valve": "PRESSURE REGULATOR", "position": "HALF", "index": 1', script)
        self.assertIn('"valve": "DISTRIBUTION", "position": "OPEN", "index": 2', script)

    def test_valve_positions_cycle_and_wrong_settings_can_be_retried(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('const VALVE_POSITIONS: Array[String] = ["CLOSED", "HALF", "OPEN"]', script)
        self.assertIn('(_valve_position_index + 1) % VALVE_POSITIONS.size()', script)
        self.assertIn('if _valve_position_index != expected_index:', script)
        self.assertIn('PRESSURE WARNING:', script)
        self.assertIn('if _valve_position_index != expected_index:', script)
        self.assertIn('completed_count += 1', script)

    def test_correct_valve_steps_persist_when_panel_reopens(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('var _completed_valve_steps: Dictionary = {}', script)
        self.assertIn('_completed_valve_steps[_active_task_id] = completed_count', script)
        self.assertIn('if not _completed_valve_steps.has(task_id):', script)

    def test_valve_task_uses_touch_sized_controls_and_shared_pause(self):
        script = (ROOT / "scripts" / "repair_task_ui.gd").read_text()
        self.assertIn('Vector2(0.0, 76.0)', script)
        self.assertIn('Vector2(0.0, 64.0)', script)
        self.assertIn('get_tree().paused = true', script)
        self.assertIn('get_tree().paused = false', script)

    def test_engineering_station_and_completion_are_connected(self):
        deck = (ROOT / "scripts" / "engineering_deck.gd").read_text()
        player = (ROOT / "scripts" / "player_controller.gd").read_text()
        self.assertIn('"life_support_pressure")', deck)
        self.assertIn('"life_support_pressure":', player)
        self.assertIn('repair_task_ui.call("open_task", repair_task_id)', player)
        self.assertIn('active_repair_target.set_meta("repair_progress", 100)', player)


if __name__ == "__main__":
    unittest.main()
