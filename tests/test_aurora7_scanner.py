from pathlib import Path
import unittest

ROOT = Path(__file__).parents[1]


class Aurora7ScannerIntegrationTests(unittest.TestCase):
    def test_scanner_exposes_discovery_and_persistence_contract(self):
        script = (ROOT / "scripts/aurora7_scanner.gd").read_text()
        for signature in (
            "func scan(",
            "func get_discoveries()",
            "func has_discovery(",
            "func save_discovery(",
            "func _load_discoveries()",
            "func _is_in_scan_cone(",
            "func _has_line_of_sight(",
        ):
            with self.subTest(signature=signature):
                self.assertIn(signature, script)
        self.assertIn('user://aurora7_investigation.cfg', script)

    def test_player_unlocks_scanner_after_toolkit_and_builds_investigation_log(self):
        script = (ROOT / "scripts/player_controller.gd").read_text()
        self.assertIn('inventory.has("Repair Toolkit")', script)
        self.assertIn('_on_scan_pressed', script)
        self.assertIn('_open_investigation_log', script)
        self.assertIn('scanner.scan(', script)
        self.assertIn('scanner.get_discoveries()', script)

    def test_engineering_deck_authors_stable_hidden_signal_clue(self):
        script = (ROOT / "scripts/engineering_deck.gd").read_text()
        self.assertIn('add_to_group("scan_clue")', script)
        self.assertIn('"eng_deck_signal_trace_01"', script)
        self.assertIn('"scan_hidden", true', script)
        self.assertIn('"SIGNAL EVIDENCE"', script)


if __name__ == "__main__":
    unittest.main()
