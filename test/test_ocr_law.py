"""Offline CLI checks. A stand-in for lit keeps the model out of the Lean build."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
PDF = b"%PDF-synthetic"


class OcrLawTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.folder = Path(temp.name)
        self.out = self.folder / "review"
        self.source = {
            "instrument": "Fixture", "edition": "test", "url": "https://example.org/law.pdf",
            "sha256": hashlib.sha256(PDF).hexdigest(),
        }
        (self.folder / "manifest.json").write_text(json.dumps({
            "source": self.source, "pages": {"2": "Pasal 1", "5": "Pasal 2"},
        }))
        (self.folder / "law.pdf").write_bytes(PDF)
        lit = self.folder / "lit"
        lit.write_text("""#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
Path("invoked").touch()
args = sys.argv[1:]
if args == ["--version"]:
    print("lit test")
elif args == ["models", "list"]:
    print("ocria-nano@test  1 MB  /tmp/models")
else:
    assert args[:2] == ["parse", "-"] and sys.stdin.buffer.read() == b"%PDF-synthetic"
    assert args[args.index("--ocr-backend") + 1] == "ocria-nano"
    assert args[args.index("--target-pages") + 1] == "2,5"
    assert args[args.index("--format") + 1] == "json" and "--extract-blocks" in args
    print(json.dumps({"total_pages": 6, "pages": json.loads(os.environ["ROWS"])}))
""")
        lit.chmod(0o755)

    def run_cli(self, rows):
        return subprocess.run([
            sys.executable, ROOT / "scripts/ocr_law.py", "manifest.json", "law.pdf",
            "--out", self.out,
        ], cwd=self.folder, capture_output=True, text=True, env={
            **os.environ, "PATH": f"{self.folder}{os.pathsep}{os.environ['PATH']}",
            "ROWS": json.dumps(rows),
        })

    def test_keeps_source_pages_and_unreviewed_status(self):
        rows = [{"page": 2, "text": "first"}, {"page": 5, "text": "second", "blocks": []}]
        result = self.run_cli(rows)
        self.assertEqual(result.returncode, 0, result.stderr)
        record = json.loads((self.out / "review.json").read_text())
        self.assertEqual(record["status"], "unreviewed")
        self.assertEqual(record["source"], self.source)
        self.assertEqual(record["model"], "ocria-nano@test")
        self.assertEqual(record["pages"], rows)
        self.assertIn("law.pdf#page=5\nPasal 2\nsecond", (self.out / "review.txt").read_text())

    def test_wrong_edition_never_reaches_lit(self):
        (self.folder / "law.pdf").write_bytes(PDF + b"changed")
        result = self.run_cli([])
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("SHA-256 mismatch", result.stderr)
        self.assertFalse((self.folder / "invoked").exists())
        self.assertFalse(self.out.exists())

    def test_rejects_missing_duplicate_or_blank_pages(self):
        first = {"page": 2, "text": "first"}
        for rows in ([first], [first, first], [first, {"page": 5, "text": " "}]):
            with self.subTest(rows=rows):
                self.assertNotEqual(self.run_cli(rows).returncode, 0)
                self.assertFalse(self.out.exists())


if __name__ == "__main__":
    unittest.main()
