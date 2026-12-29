"""Fetch full payloads; accept only the exact bytes pinned in downloads.json."""
import hashlib
import io
import json
import os
import platform
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

from restore import HOME, ROOT, Restore

LOCK = json.loads((ROOT / "downloads.json").read_text())
CACHE = Path(os.environ.get("XDG_CACHE_HOME", HOME / ".cache")) / "desktop-move"


def sha256(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def fetch(name):
    meta = LOCK[name]
    CACHE.mkdir(parents=True, exist_ok=True)
    out = CACHE / name
    if out.is_file() and sha256(out) == meta["sha256"]:
        return out
    for url in filter(None, (meta["url"], meta.get("fallback"))):
        print("Fetching", url, flush=True)
        with tempfile.NamedTemporaryFile(dir=CACHE) as f:
            result = subprocess.run(["curl", "--fail", "--silent", "--show-error", "--location",
                                     "--proto", "=https", "--proto-redir", "=https", "--connect-timeout", "15",
                                     "--max-time", "300", "--retry", "2", "-H", "Accept: application/octet-stream",
                                     "-o", f.name, url])
            if result.returncode or not os.stat(f.name).st_size:
                continue
            if sha256(Path(f.name)) != meta["sha256"]:
                print("Rejected: content checksum mismatch.", file=sys.stderr)
                continue
            # Both files are in the same cache directory; publish only verified content.
            tmp = Path(f.name + ".verified")
            os.link(f.name, tmp)
            tmp.replace(out)
            return out
    raise RuntimeError(f"No source delivered the locked bytes for {name}")


def wallpaper(original, r):
    from PIL import Image, ImageDraw, ImageFont, ImageOps
    wall = HOME / ".local/share/wallpapers/SageMist/contents"
    prev = HOME / ".local/share/plasma/look-and-feel/local.sagegreen.desktop/contents/previews"
    resample = getattr(Image, "Resampling", Image).LANCZOS
    def save(im, path, **opts):
        data = io.BytesIO()
        im.save(data, format="JPEG" if path.suffix == ".jpg" else "PNG", **opts)
        r.put(path, data.getvalue())
    with Image.open(original) as im:
        if im.size != (4483, 2989):
            raise ValueError("Unexpected source photograph dimensions")
        # Reproduce the host's intermediate JPEG and color grade.
        buf = io.BytesIO()
        im.convert("RGB").save(buf, format="JPEG", quality=96)
        buf.seek(0)
        src = Image.open(buf).convert("RGB")
    toned = ImageOps.colorize(ImageOps.grayscale(src), "#14251f", "#dce3cf", mid="#6d866e")
    sage = Image.blend(toned, src, .20)
    for w,h in [(3840,2160), (1920,1080), (1080,1920)]:
        crop = ImageOps.fit(sage, (w,h), resample, centering=(.5,.36) if w>h else (.58,.5))
        save(crop, wall/"images"/f"{w}x{h}.jpg", quality=92, optimize=True)
    preview = ImageOps.fit(sage, (720,405), resample, centering=(.5,.36))
    save(preview, wall/"screenshot.png")
    draw = ImageDraw.Draw(preview)
    draw.rectangle((0,0,720,24), fill="#354538")
    font = ImageFont.truetype("DejaVuSans.ttf",12)
    draw.text((12,4), "Sage Green", font=font, fill="#dce5d6")
    for i,col in enumerate(["#455b46","#95c3ad","#afc99e","#dce5d6"]):
        draw.rounded_rectangle((628+i*20,7,641+i*20,17), radius=3, fill=col)
    save(preview, prev/"preview.png")
    save(preview, prev/"fullscreenpreview.jpg", quality=90)


def install():
    r = Restore()
    arch = {"aarch64":"arm64", "arm64":"arm64", "x86_64":"x86_64"}[platform.machine()]
    for n in LOCK:
        if n.endswith(".ttf"):
            r.put(HOME / ".local/share/fonts" / n, fetch(n).read_bytes())
    wallpaper(fetch("sage-original.jpg"), r)
    nv = fetch(f"nvim-linux-{arch}.tar.gz")
    prefix = HOME / ".local/opt" / f"desktop-move-nvim-0.12.4-{arch}"
    if not prefix.exists():
        prefix.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=prefix.parent) as d:
            subprocess.run(["tar", "-xzf", nv, "-C", d, "--no-same-owner"], check=True)
            (Path(d)/f"nvim-linux-{arch}").rename(prefix)
    subprocess.run([prefix/"bin/nvim", "--version"], check=True, stdout=subprocess.DEVNULL)
    r.link(HOME/".local/bin/nvim", prefix/"bin/nvim")
    r.link(HOME/".local/bin/vim", "nvim")
    star = fetch("starship-" + ("aarch64" if arch == "arm64" else arch) + "-unknown-linux-musl.tar.gz")
    with tarfile.open(star) as t:
        r.put(HOME/".local/bin/starship", t.extractfile("starship").read(), 0o755)
    subprocess.run([HOME/".local/bin/starship", "--version"], check=True)


if __name__ == "__main__":
    if sys.argv[1:] == ["--verify-all"]:
        for name in LOCK:
            print("Verified:", fetch(name).name, flush=True)
    else:
        install()
