"""What this copy adds to the original: settings per app, the limit of testers, the Darija report, apps that draw themselves."""
import importlib.util
import json
import os
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import app_settings  # noqa: E402
import rapport  # noqa: E402

_spec = importlib.util.spec_from_file_location("android_screen_drawn", ROOT / "scripts/android/screen.py")   # web has a screen.py too
screen = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(screen)


class AppSettings(unittest.TestCase):
    def test_every_app_is_complete(self):
        ids = {p["id"] for p in json.loads((ROOT / "personas.json").read_text(encoding="utf-8"))}
        for f in (ROOT / "apps").glob("*/app.json"):
            s = app_settings.settings(f.parent.name, {})
            self.assertTrue((ROOT / s["brief"]).is_file(), f)
            self.assertLessEqual(set(s["android_personas"].split(",")), ids)

    def test_an_input_wins_and_a_typing_error_stops(self):
        self.assertEqual(app_settings.settings("anylens", {"REF": "v2"})["ref"], "v2")
        for wrong in ("../anylens", "nothing", ""):
            with self.assertRaises(SystemExit):
                app_settings.settings(wrong, {})
        with tempfile.TemporaryDirectory() as d:
            (Path(d) / "apps/x").mkdir(parents=True)
            for text in ('{"app_id": "a.b", "personas": "anna"}', "{", '{"app_id": "a\\nb"}', "{}"):
                (Path(d) / "apps/x/app.json").write_text(text)
                with self.assertRaises(SystemExit):
                    app_settings.settings("x", {}, Path(d))


class MostTesters(unittest.TestCase):
    def run_matrix(self, personas, most):
        env = dict(os.environ, PERSONAS=personas, PLATFORM="android", MAX_TESTERS=most)
        return subprocess.run([sys.executable, "scripts/matrix.py"], cwd=ROOT, env=env, capture_output=True, text=True)

    def test_two_pass_and_more_stop(self):
        self.assertEqual(self.run_matrix("salma,mehdi", "2").returncode, 0)
        self.assertNotEqual(self.run_matrix("salma,mehdi,anna", "2").returncode, 0)
        self.assertEqual(self.run_matrix("all", "").returncode, 0)


class Drawn(unittest.TestCase):
    def test_only_an_app_without_names_is_told_apart_by_its_picture(self):
        try:
            from PIL import Image
        except ImportError:
            self.skipTest("Pillow is not installed")
        tree = '<hierarchy><node package="com.android.systemui" text="12:00"/><node package="a.b" text="{}" content-desc=""/></hierarchy>'
        black, white = Image.new("RGB", (100, 200)), Image.new("RGB", (100, 200), "white")
        bare = ET.fromstring(tree.format(""))
        self.assertNotEqual(screen.drawn(bare, black, "a.b"), screen.drawn(bare, white, "a.b"))
        self.assertEqual(screen.drawn(ET.fromstring(tree.format("Hello")), black, "a.b"), [])
        self.assertEqual(screen.drawn(bare, black, "other"), [])


class Rapport(unittest.TestCase):
    def test_worst_first_with_its_picture_and_nothing_unescaped(self):
        with tempfile.TemporaryDirectory() as d:
            for who, issues in {
                "salma": [{"title": "Tiny gap", "severity": "cosmetic", "screens": ["01"], "darija": "الفراغ صغير"}],
                "mehdi": [{"title": "Stop button <b>does nothing</b>", "severity": "blocker", "screens": ["../../02", "02"], "darija": "الزر Stop ما كيخدمش<script>"},
                          "not an issue", {"title": "No Darija here", "severity": "major"}],
            }.items():
                r = Path(d) / who / "results" / who
                r.mkdir(parents=True)
                for shot in ("01.png", "02.png"):
                    (r / shot).write_bytes(b"picture")
                (r / "findings.json").write_text(json.dumps({"score": 6, "opinion_darija": "زوين", "issues": issues}), encoding="utf-8")
            page = rapport.page(d)
        order = [page.index(x) for x in ("ما كيخدمش", "الفراغ صغير", "No Darija here")]
        self.assertEqual(order, sorted(order))   # what cites no screenshot goes last, as in SUMMARY.md
        self.assertEqual(page.count("data:image/png"), 2)
        self.assertNotIn("<script>", page)
        self.assertNotIn("<b>does", page)

    def test_a_run_with_nothing(self):
        with tempfile.TemporaryDirectory() as d:
            self.assertIn("ما لقاو حتى مشكل", rapport.page(d))


if __name__ == "__main__":
    unittest.main()
