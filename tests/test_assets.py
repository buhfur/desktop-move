import hashlib
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import assets


class Downloads(unittest.TestCase):
    def test_rejects_successful_error_page_before_fallback_and_rechecks_cache(self):
        good = b"expected release"
        meta = {"url": "https://primary.test/pkg", "fallback": "https://fallback.test/pkg",
                "sha256": hashlib.sha256(good).hexdigest()}
        requests = []
        def download(args):
            url = args[-1]
            requests.append(url)
            Path(args[args.index("-o")+1]).write_bytes(good if url == meta["fallback"] else b"<html>missing</html>")
            return subprocess.CompletedProcess(args, 0)
        with tempfile.TemporaryDirectory() as tmp, patch.object(assets, "CACHE", Path(tmp)), \
                patch.object(assets, "LOCK", {"pkg": meta}), patch.object(assets.subprocess, "run", download):
            (Path(tmp)/"pkg").write_bytes(b"bad cache")
            self.assertEqual(assets.fetch("pkg").read_bytes(), good)
            self.assertEqual(assets.fetch("pkg").read_bytes(), good)
            self.assertEqual(requests, [meta["url"], meta["fallback"]])

    def test_failed_transfer_never_installs_partial_content(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(assets, "CACHE", Path(tmp)), \
                patch.object(assets, "LOCK", {"pkg":{"url":"https://example.test/pkg","sha256":"unused"}}), \
                patch.object(assets.subprocess, "run", return_value=subprocess.CompletedProcess([], 22)):
            with self.assertRaises(RuntimeError):
                assets.fetch("pkg")
            self.assertEqual(list(Path(tmp).iterdir()), [])
