from pathlib import Path
import unittest


class MainMenuCharacterTests(unittest.TestCase):
    def test_main_menu_uses_connected_procedural_engineer(self):
        scene = (Path(__file__).parents[1] / "scenes" / "main_menu.tscn").read_text()
        self.assertIn('path="res://scenes/engineer_character.tscn" id="3_engineer"', scene)
        self.assertNotIn('path="res://scenes/aurora7_engineer.tscn" id="3_engineer"', scene)


if __name__ == "__main__":
    unittest.main()
