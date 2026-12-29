"""Install reviewed files only. Back up changed destinations rather than replacing directories."""
import json
import os
import shutil
import re
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HOME = Path.home()


class Restore:
    def __init__(self):
        stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S.%fZ")
        self.backup = HOME / ".local/state/desktop-move/backups" / stamp

    def prepare(self, dest):
        dest.parent.resolve().relative_to(HOME.resolve())
        dest.parent.mkdir(parents=True, exist_ok=True)
        if dest.is_symlink() or dest.is_file():
            backup = self.backup / dest.relative_to(HOME)
            backup.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(dest, backup, follow_symlinks=False)
        elif dest.exists():
            raise RuntimeError(f"Expected a file, found directory: {dest}")

    def put(self, dest, data, mode=0o644):
        if dest.is_file() and not dest.is_symlink() and dest.read_bytes() == data:
            if mode & 0o111:
                dest.chmod(mode)
            return
        self.prepare(dest)
        with tempfile.NamedTemporaryFile(dir=dest.parent, delete=False) as f:
            f.write(data)
        os.chmod(f.name, mode)
        os.replace(f.name, dest)

    def link(self, dest, target):
        if dest.is_symlink() and os.readlink(dest) == str(target):
            return
        self.prepare(dest)
        if dest.is_file() or dest.is_symlink():
            dest.unlink()
        dest.symlink_to(target)


def restore():
    r = Restore()
    profile = ROOT / "profile"
    for src in sorted(profile.rglob("*")):
        if not src.is_file():
            continue
        rel = src.relative_to(profile)
        data = src.read_bytes()
        if rel.as_posix() == ".config/tmux/tmux.conf":
            data = data.replace(b"@ZSH@", os.fsencode(shutil.which("zsh") or "/usr/bin/zsh"))
        if rel.as_posix() == ".config/alacritty/alacritty.toml" and shutil.which("alacritty"):
            version = subprocess.check_output(["alacritty", "--version"], text=True)
            major, minor = map(int, re.search(r"(\d+)\.(\d+)", version).groups())
            if (major, minor) >= (0, 14):
                data = data.replace(b"\nimport = ", b"\n[general]\nimport = ", 1)
            elif (major, minor) < (0, 13):
                r.put(HOME / ".config/alacritty/alacritty.yml", (ROOT / "compat/alacritty.yml").read_bytes())
        r.put(HOME / rel, data, 0o755 if rel.parent.as_posix() == ".local/bin" else 0o644)
    r.link(HOME / ".config/nvim/colors/sage.vim", "../../../.vim/colors/sage.vim")
    r.link(HOME / ".zshrc", ".config/zsh/.zshrc")
    r.link(HOME / ".config/zsh/.zshenv", "../../.zshenv")
    dolphin = Path("/usr/share/dbus-1/services/org.kde.dolphin.FileManager1.service")
    if dolphin.is_file():
        r.link(HOME / ".local/share/dbus-1/services/org.freedesktop.FileManager1.service", dolphin)
    style = HOME / ".local/share/plasma/desktoptheme/SageGreen"
    stock = Path("/usr/share/plasma/desktoptheme/default")
    for d in sorted(stock.glob("*")):
        if d.is_dir():
            r.link(style / d.name, d)
    settings = HOME / ".var/app/dev.vencord.Vesktop/config/vesktop/settings/settings.json"
    obj = json.loads(settings.read_text()) if settings.exists() else {}
    themes = obj.setdefault("enabledThemes", [])
    if "SageGreen.theme.css" not in themes:
        themes.append("SageGreen.theme.css")
        r.put(settings, (json.dumps(obj, indent=4) + "\n").encode(), 0o600)
    # Desktop Entry Exec does not expand $HOME or ~; quote the real destination.
    cmd = str(HOME / ".local/bin/desktop-move-plasma")
    for ch in ('\\', '"', '`', '$'):
        cmd = cmd.replace(ch, '\\' + ch)
    entry = ('[Desktop Entry]\nType=Application\nName=Apply Sage desktop\nOnlyShowIn=KDE;\nX-KDE-autostart-phase=2\n'
             f'Exec="{cmd.replace(chr(92), chr(92)*2).replace("%", "%%")}"\n')
    r.put(HOME / ".config/autostart/desktop-move.desktop", entry.encode())
    print("Profile installed." + (f" Previous files: {r.backup}" if r.backup.exists() else ""))


if __name__ == "__main__":
    restore()
