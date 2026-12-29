#!/usr/bin/env bash
# Scan the entire prospective Git tree, not just the diff or working directory.
set -euo pipefail
cd -- "$(git rev-parse --show-toplevel)"
tree=$(mktemp -d)
trap 'rm -rf -- "$tree"' EXIT
git checkout-index --all --prefix="$tree/"
python3 - "$tree" <<'PY'
from pathlib import Path
import re, sys
tree = Path(sys.argv[1])
blocked_names = {".exports", ".netrc", ".npmrc", ".git-credentials", ".env", "cookies", "logins.json"}
blocked_dirs = {".ssh", ".gnupg", "sessiondata", "leveldb", "crashpad", "backups"}
bad = []
for f in tree.rglob("*"):
    rel = f.relative_to(tree)
    if f.is_symlink() or f.name.lower() in blocked_names or any(p.lower() in blocked_dirs for p in rel.parts):
        bad.append(rel)
    elif f.is_file():
        try:
            text = f.read_text()
        except UnicodeDecodeError:
            bad.append(rel)  # This repo only needs reviewable text; assets are fetched separately.
            continue
        if re.search(r'(?im)^\s*(?:export\s+)?(?:[\w-]*(?:password|api[_-]?key|access[_-]?token|client[_-]?secret))\s*[:=]\s*["\']?[^\s$"\'{}]{6,}', text):
            bad.append(rel)
if bad:
    sys.exit("Review these paths before publishing:\n" + "\n".join(map(str,bad)))
PY
gitleaks detect --no-git --redact --source "$tree"
