"""Restore only public, pinned plugin checkouts. Keep local work on conflicts."""
import subprocess
import tempfile
from pathlib import Path

from restore import ROOT, HOME, Restore


def git(d, *args):
    return subprocess.check_output(["git", "-C", d, *args], text=True).strip()


def install():
    for line in (ROOT / "plugins.lock").read_text().splitlines():
        rel, url, rev = line.split()
        dest = HOME / rel
        if dest.exists():
            if not (dest / ".git").exists() or git(dest, "rev-parse", "HEAD") != rev:
                raise RuntimeError(f"{dest} already exists at another revision; move it aside and rerun.")
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
            repo = Path(tmp) / "checkout"
            subprocess.run(["git", "init", "-q", repo], check=True)
            git(repo, "remote", "add", "origin", url)
            git(repo, "fetch", "--quiet", "--depth=1", "origin", rev)
            git(repo, "checkout", "--quiet", "--detach", "FETCH_HEAD")
            if git(repo, "rev-parse", "HEAD") != rev:
                raise RuntimeError(f"Unexpected plugin revision for {url}")
            repo.rename(dest)
    Restore().link(HOME / ".vim/autoload/plug.vim", HOME / ".local/share/desktop-move/vim-plug/plug.vim")
    # Startup should use the restored lockfile and not need to bootstrap lazy.nvim.
    subprocess.run([HOME / ".local/bin/nvim", "--headless", "-i", "NONE",
                    "+if g:colors_name !=# 'sage' || v:errmsg !=# '' | cquit 1 | endif", "+qa"], check=True)


if __name__ == "__main__":
    install()
