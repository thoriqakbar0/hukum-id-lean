"""Check registry references and guard against explicit proof gaps."""
import json
import re
from pathlib import Path
from urllib.parse import urlsplit

root = Path(__file__).resolve().parents[1]
data = json.loads((root / "corpus/provisions.json").read_text())
official = {"peraturan.bpk.go.id", "www.pajak.go.id", "pajak.go.id", "stats.pajak.go.id", "jdih.kemenkeu.go.id"}
assert data, "No provisions cataloged"
assert len({r["id"] for r in data}) == len(data), "Duplicate provision ID"
assert len({(r["module"], r["declaration"]) for r in data}) == len(data), "Duplicate declaration mapping"
for r in data:
    url = urlsplit(r["url"])
    assert url.scheme == "https" and url.hostname in official, r["id"]
    assert r["coverage"] in {"partial", "scoped"} and r["limits"] and r["pinpoint"], r["id"]
    mod = (root / r["module"]).resolve()
    assert mod.is_relative_to(root / "HukumID") and mod.suffix == ".lean", mod
    assert re.search(r"(?m)^def " + re.escape(r["declaration"]) + r"\b", mod.read_text()), r["id"]
lean_files = [root / "HukumID.lean"]
for directory in ("HukumID", "app", "test"):
    lean_files.extend((root / directory).rglob("*.lean"))
for p in lean_files:
    assert not re.search(r"\b(?:sorry|admit|axiom|native_decide)\b", p.read_text()), p
print(f"{len(data)} provision entries checked")
