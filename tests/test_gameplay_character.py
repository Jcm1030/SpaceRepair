from pathlib import Path
import unittest


ROOT = Path(__file__).parents[1]


class GameplayCharacterTests(unittest.TestCase):
    def test_player_uses_connected_procedural_engineer(self):
        scene = (ROOT / "scenes" / "player.tscn").read_text()
        self.assertIn('path="res://scenes/engineer_character.tscn" id="3_engineer"', scene)
        self.assertNotIn('path="res://scenes/aurora7_engineer.tscn" id="3_engineer"', scene)

    def test_procedural_arm_sections_overlap_to_form_connected_suit(self):
        script = (ROOT / "scripts" / "engineer_character.gd").read_text()
        self.assertIn('Vector3(-0.29, 1.37, 0.0)', script)
        self.assertIn('Vector3(-0.34, 1.08, 0.0)', script)
        self.assertIn('Vector3(-0.35, 0.78, -0.015)', script)
        self.assertIn('"LeftShoulder"', script)
        self.assertIn('"LeftUpperArm"', script)
        self.assertIn('"LeftGlove"', script)


if __name__ == "__main__":
    unittest.main()
