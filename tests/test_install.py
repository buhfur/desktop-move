import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Restore(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("XDG_")}
        self.env.update(HOME=tmp.name, PYTHONDONTWRITEBYTECODE="1")

    def run_install(self, *args):
        return subprocess.run(["bash", str(ROOT / "install.sh"), *args], env=self.env,
                              text=True, capture_output=True)

    def test_plans_do_not_write_or_install(self):
        for manager in ("apt", "dnf", "pacman"):
            r = self.run_install("--plan", "--manager", manager)
            self.assertEqual(r.returncode, 0, r.stderr)
            for app in ("kitty", "alacritty", "tmux", "plasma-desktop"):
                self.assertIn(app, r.stdout)
        self.assertEqual(list(self.home.iterdir()), [])

    def test_offline_restore_and_repeat(self):
        conf = self.home / ".config/kitty/kitty.conf"
        conf.parent.mkdir(parents=True)
        conf.write_text("font_size 21\n")
        vesktop = self.home / ".var/app/dev.vencord.Vesktop/config/vesktop/settings/settings.json"
        vesktop.parent.mkdir(parents=True)
        vesktop.write_text('{"enabledThemes":["old.css"],"other":123}')
        for _ in range(2):
            r = self.run_install("--files-only")
            self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("include themes/sage.conf", conf.read_text())
        backups = list(self.home.glob(".local/state/desktop-move/backups/*/.config/kitty/kitty.conf"))
        self.assertEqual([p.read_text() for p in backups], ["font_size 21\n"])
        self.assertEqual(json.loads(vesktop.read_text()),
                         {"enabledThemes": ["old.css", "SageGreen.theme.css"], "other": 123})
        self.assertEqual((self.home / ".config/nvim/colors/sage.vim").read_bytes(),
                         (self.home / ".vim/colors/sage.vim").read_bytes())
        self.assertTrue((self.home / ".config/autostart/desktop-move.desktop").exists())
        self.assertFalse((self.home / ".exports").exists())

    def test_unknown_manager_fails_before_writes(self):
        self.assertNotEqual(self.run_install("--plan", "--manager", "imaginary").returncode, 0)
        self.assertEqual(list(self.home.iterdir()), [])
