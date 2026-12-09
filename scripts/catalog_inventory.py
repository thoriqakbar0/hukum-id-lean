#!/usr/bin/env python3
"""Freeze or validate public Ditjen PP catalog metadata; no network during checks."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1] / "corpus/national"
ORIGIN = "https://www.peraturan.go.id"
KINDS = ("uu", "perppu", "pp", "perpres")
LISTED = re.compile(rb"Ditampilkan ([0-9.]+) - ([0-9.]+) data dari ([0-9.]+) Peraturan")
LINK = re.compile(rb'<p>\s*<a href="(/id/[^"]+)" title="lihat detail"')
SLUG = re.compile(r"/id/[a-z0-9][a-zA-Z0-9%_.-]*")


def digest(blob):
    return hashlib.sha256(blob).hexdigest()


def collect(directory, kind):
    urls = Counter()
    evidence = []
    total = None
    page = 1
    while total is None or (page - 1) * 50 < total:
        raw = (directory / f"{kind}-{page}.html").read_bytes()
        match = LISTED.search(raw)
        if match is None:
            raise ValueError(f"{kind}/{page}: missing paginator")
        listed = int(match[3].replace(b".", b""))
        if total is not None and total != listed:
            raise ValueError(f"{kind}/{page}: listing changed size")
        total = listed
        paths = [x.decode("ascii") for x in LINK.findall(raw)]
        active = re.search(rb'<li class="active"><a href="[^"]+" data-page="([0-9]+)"', raw)
        if not active or int(active[1]) != page - 1 or len(paths) != min(50, total - (page - 1) * 50):
            raise ValueError(f"{kind}/{page}: wrong page range or incomplete result")
        if not all(SLUG.fullmatch(p) for p in paths):
            raise ValueError(f"{kind}/{page}: unexpected detail URL")
        urls.update(paths)
        evidence.append(digest(raw))
        page += 1
    content = "".join(p + "\n" for p in sorted(urls)).encode()
    return content, {
        "list_url": f"{ORIGIN}/{kind}?page={{page}}&per-page=50",
        "reported_rows": total,
        "unique_urls": len(urls),
        "repeat_rows": total - len(urls),
        "sha256": digest(content),
        "page_sha256_in_order": evidence,
    }


def check():
    m = json.loads((ROOT / "official-catalog.json").read_text())
    for kind, record in m["categories"].items():
        if kind not in KINDS:
            raise ValueError(f"unknown kind {kind}")
        data = (ROOT / f"official-{kind}.txt").read_bytes()
        paths = data.decode("ascii").splitlines()
        if (paths != sorted(set(paths)) or not all(SLUG.fullmatch(p) for p in paths)
                or digest(data) != record["sha256"] or len(paths) != record["unique_urls"]
                or len(paths) + record["repeat_rows"] != record["reported_rows"]
                or len(record["page_sha256_in_order"]) != (record["reported_rows"] + 49) // 50):
            raise ValueError(f"{kind}: catalog snapshot mismatch")
        print(f"Official {kind.upper()}: {len(paths)}/{record['reported_rows']} unique URLs / listed rows")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--from-pages", type=Path, help="trusted, previously downloaded official HTML pages")
    p.add_argument("--date", help="retrieval date in WIB (YYYY-MM-DD)")
    p.add_argument("--kind", nargs="+", choices=KINDS)
    args = p.parse_args()
    if args.from_pages:
        if not args.date or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", args.date) or not args.kind:
            p.error("--from-pages requires --date and --kind")
        entries = {k: collect(args.from_pages, k) for k in dict.fromkeys(args.kind)}
        for k, (data, _) in entries.items():
            (ROOT / f"official-{k}.txt").write_bytes(data)
        manifest = {"retrieved_asia_jakarta": args.date, "categories": {k: v[1] for k, v in entries.items()}}
        (ROOT / "official-catalog.json").write_text(json.dumps(manifest, indent=2) + "\n")
    check()


if __name__ == "__main__":
    main()
