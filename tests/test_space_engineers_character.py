from pathlib import Path
import unittest

ROOT = Path(__file__).parents[1]


class SpaceEngineersCharacterTests(unittest.TestCase):
    def test_player_and_menu_use_the_colored_astronaut_scene(self):
        for relative in ("scenes/player.tscn", "scenes/main_menu.tscn"):
            scene = (ROOT / relative).read_text()
            self.assertIn('path="res://scenes/space_engineers_character.tscn"', scene)
            self.assertNotIn('path="res://scenes/engineer_character.tscn"', scene)

    def test_character_scene_instantiates_repository_astronaut(self):
        scene = (ROOT / "scenes/space_engineers_character.tscn").read_text()
        self.assertIn('path="res://assets/characters/space_engineers_astronaut.glb"', scene)
        self.assertIn('path="res://scripts/space_engineers_character.gd"', scene)

    def test_astronaut_gets_unit_scale_upright_orientation_and_material_overrides(self):
        script = (ROOT / "scripts/space_engineers_character.gd").read_text()
        self.assertIn('model.rotation.x = -PI / 2.0', script)
        self.assertIn('model.scale = Vector3.ONE * 0.01', script)
        self.assertIn('mesh_instance.material_override = material', script)
        for color in ("#334D63", "#061D2B", "#B7C7D1", "#F28C28", "#28D7E8"):
            self.assertIn(color, script)


if __name__ == "__main__":
    unittest.main()
