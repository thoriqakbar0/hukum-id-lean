#!/usr/bin/env python3
"""Offline lookup and reproducibility checks for an as-enacted discovery index."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import tarfile

ROOT = Path(__file__).resolve().parents[1] / "corpus/national"
FOLDERS = {
    "UU": "undang-undang",
    "PERPPU": "peraturan-pemerintah-pengganti-undang-undang",
    "PP": "peraturan-pemerintah",
    "PERPRES": "peraturan-presiden",
    "UU-DARURAT": "undang-undang-darurat",
}
FORMAT = re.compile(r"([0-9]+)-([a-z0-9-]+)")
ARTICLE = re.compile(r"pasal-[0-9]+[a-z]*\.md")


def digest(data):
    return hashlib.sha256(data).hexdigest()


def from_archive(archive, manifest):
    if digest(archive.read_bytes()) != manifest["archive_sha256"]:
        raise ValueError("archive does not match the pinned SHA-256")
    root_name = f"indonesia-law-{manifest['commit']}"
    by_folder = {v: k for k, v in FOLDERS.items()}
    groups = {kind: Counter() for kind in (*FOLDERS, "UUD")}
    with tarfile.open(archive, "r:gz") as tar:
        for entry in tar:
            parts = Path(entry.name).parts
            if not parts or parts[0] != root_name:
                raise ValueError("unexpected archive root")
            if not entry.isfile():
                continue
            if len(parts) == 5 and parts[1] in by_folder and (
                parts[4] == "README.md" or ARTICLE.fullmatch(parts[4])
            ):
                kind = by_folder[parts[1]]
                key = (parts[2], parts[3])
                groups[kind][key] += int(bool(ARTICLE.fullmatch(parts[4])))
            elif len(parts) == 3 and parts[1] == "uud-1945" and (
                parts[2] == "README.md" or ARTICLE.fullmatch(parts[2])
            ):
                groups["UUD"][("1945", "uud-1945")] += int(bool(ARTICLE.fullmatch(parts[2])))
    return {
        kind: "".join(f"{year}\t{slug}\t{n}\n" for (year, slug), n in sorted(rows.items()))
        for kind, rows in groups.items()
    }


def load(manifest):
    rows = []
    for kind, expected in manifest["categories"].items():
        raw = (ROOT / f"{kind.lower()}.tsv").read_bytes()
        if digest(raw) != expected["sha256"]:
            raise ValueError(f"{kind}: inventory bytes changed")
        entries = []
        for line in raw.decode("utf-8").splitlines():
            year, slug, count = line.split("\t")
            match = FORMAT.fullmatch(slug)
            if not re.fullmatch(r"[0-9]{4}", year) or not count.isascii() or not count.isdecimal():
                raise ValueError(f"{kind}: malformed row {line}")
            if kind == "UUD" and (year, slug) == ("1945", "uud-1945"):
                number, path = "1945", slug
            elif kind in FOLDERS and match:
                number, path = str(int(match[1])), f"{FOLDERS[kind]}/{year}/{slug}"
            else:
                raise ValueError(f"{kind}: malformed path {line}")
            entries.append((year, slug, int(count), number, path))
        if len(entries) != expected["instruments"] or sum(e[2] for e in entries) != expected["article_files"]:
            raise ValueError(f"{kind}: inventory totals disagree with manifest")
        keys = [(e[0], e[1]) for e in entries]
        if keys != sorted(set(keys)):
            raise ValueError(f"{kind}: duplicate or unsorted paths")
        # Distinct upstream paths for the same nominal citation remain visible.
        rows.extend((kind, *e) for e in entries)
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path, help="verify against the original pinned archive")
    parser.add_argument("--find", nargs=3, metavar=("KIND", "NUMBER", "YEAR"))
    args = parser.parse_args()
    manifest = json.loads((ROOT / "manifest.json").read_text())
    rows = load(manifest)
    if args.archive:
        for kind, content in from_archive(args.archive, manifest).items():
            if content.encode() != (ROOT / f"{kind.lower()}.tsv").read_bytes():
                raise ValueError(f"{kind}: archive reproduction mismatch")
    if args.find:
        kind, number, year = args.find
        hits = [r for r in rows if (r[0], r[4], r[1]) == (kind.upper(), number, year)]
        official = ROOT / f"official-{kind.lower()}.txt"
        candidate = f"/id/{kind.lower()}-no-{number}-tahun-{year}"
        found = kind.lower() in {"uu", "perppu", "pp", "perpres"} and official.is_file() and candidate in official.read_text().splitlines()
        if found:
            print(f"https://www.peraturan.go.id{candidate} (official catalog metadata)")
        if not hits and not found:
            parser.exit(1, "Outside this index (not evidence of nonexistence).\n")
        for kind, year, slug, count, number, path in hits:
            print(f"{kind} {number}/{year}: {count} pasal-shaped files; discovery only")
            print(f"https://github.com/lexifina/indonesia-law/tree/{manifest['commit']}/{path}")
        return
    for kind, m in manifest["categories"].items():
        print(f"{kind}: {m['instruments']} instrument entries; {m['article_files']} pasal-shaped files")
    print(f"Total: {len(rows)} instrument entries (discovery, not current law)")


if __name__ == "__main__":
    main()
