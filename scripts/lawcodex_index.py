#!/usr/bin/env python3
"""Generate or query a pinned, non-consolidated LawCodex Pasal discovery index."""
import argparse
from collections import Counter
import gzip
import hashlib
import io
import json
from pathlib import Path, PurePosixPath
import re
import tarfile
from urllib.parse import quote, urlsplit

ROOT = Path(__file__).resolve().parents[1] / "corpus" / "lawcodex"
TYPES = ("uud-1945", "uu", "uu-darurat", "perppu", "pp", "perpres")
COMMIT = "d79037f9415ecd5507ac89e99d44224f2de14915"
ARCHIVE_SHA256 = "45c09613390d832210c23cb562de7871c00ed5f60caa01ba92d1425f3ae25dc2"
PASAL = re.compile(r"^[ \t]*(?:#{1,6}[ \t]+)?(?:\*\*)?Pasal[ \t]+([0-9]+[A-Z]{0,2}|[IVXLCDM]{1,8})(?:\*\*)?[ \t]*[.:]?[ \t]*$", re.I)
APPENDIX = re.compile(r"^[ \t]*(?:#{1,3}[ \t]+)?(?:\*\*)?(PENJELASAN|LAMPIRAN)(?:\*\*)?[ \t]*$", re.I)
NUMERIC = re.compile(r"(\d+)([A-Z]{0,2})")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def parse(text):
    """Record standalone label candidates, not legal hierarchy or effective text."""
    first = text.splitlines()
    start = 0
    source = None
    if first and first[0].strip() == "---":
        try:
            start = first.index("---", 1) + 1
        except ValueError:
            return source, [], []
        for header in first[1:start - 1]:
            if header.startswith("source: "):
                url = header[8:].strip().strip('"\'')
                p = urlsplit(url)
                if p.scheme == "https" and p.hostname and p.hostname.endswith(".go.id"):
                    source = url
                break
    body, appendix = [], []
    found_appendix = False
    for line_number, line in enumerate(first[start:], start + 1):
        if APPENDIX.fullmatch(line):
            found_appendix = True
        m = PASAL.fullmatch(line)
        if m:
            label = m[1].upper()
            n = NUMERIC.fullmatch(label)
            if n:
                label = str(int(n[1])) + n[2]
            (appendix if found_appendix else body).append([label, line_number])
    return source, body, appendix


def path_kind(p):
    if len(p) < 2 or p[0] not in TYPES or not p[-1].endswith(".md"):
        return None
    if p[0] == "uud-1945":
        return p[0] if len(p) == 2 else None
    return p[0] if len(p) == 3 and re.fullmatch(r"[0-9]{4}", p[1]) else None


def pull(archive):
    with archive.open("rb") as f:
        if hashlib.file_digest(f, "sha256").hexdigest() != ARCHIVE_SHA256:
            raise ValueError("archive hash mismatch")
    rows = {kind: [] for kind in TYPES}
    with tarfile.open(archive, "r|gz") as tar:
        for m in tar:
            p = PurePosixPath(m.name).parts
            if not p or p[0] != f"id-{COMMIT}":
                raise ValueError("unexpected archive root")
            p = p[1:]
            kind = path_kind(p)
            if not m.isfile() or not kind:
                continue
            source, body, appendix = parse(tar.extractfile(m).read().decode("utf-8-sig"))
            rows[kind].append(["/".join(p), source, body, appendix])
    return {k: sorted(v) for k, v in rows.items()}


def payload(rows):
    return "".join(json.dumps(r, ensure_ascii=True, separators=(",", ":")) + "\n" for r in rows).encode()


def stats(rows):
    body = sum(len(r[2]) for r in rows)
    unique = sum(len({h[0] for h in r[2]}) for r in rows)
    return {
        "instruments": len(rows),
        "instruments_with_body_candidates": sum(bool(r[2]) for r in rows),
        "distinct_document_labels": unique,
        "body_heading_occurrences": body,
        "repeated_body_occurrences": body - unique,
        "appendix_heading_occurrences": sum(len(r[3]) for r in rows),
        "official_source_links": sum(bool(r[1]) for r in rows),
    }


def compressed(raw):
    out = io.BytesIO()
    with gzip.GzipFile(fileobj=out, mode="wb", filename="", mtime=0) as handle:
        handle.write(raw)
    return out.getvalue()


def write(rows):
    ROOT.mkdir(parents=True, exist_ok=True)
    categories = {}
    for kind, rs in rows.items():
        raw = payload(rs)
        packed = compressed(raw)
        (ROOT / f"{kind}.jsonl.gz").write_bytes(packed)
        categories[kind] = {**stats(rs), "sha256": sha(packed), "decoded_sha256": sha(raw)}
    m = {"commit": COMMIT, "archive_sha256": ARCHIVE_SHA256, "categories": categories}
    (ROOT / "manifest.json").write_text(json.dumps(m, indent=2) + "\n")


def checked():
    manifest = json.loads((ROOT / "manifest.json").read_text())
    if (manifest["commit"], manifest["archive_sha256"], set(manifest["categories"])) != (
            COMMIT, ARCHIVE_SHA256, set(TYPES)):
        raise ValueError("manifest does not identify the expected archive and categories")
    catalog = {}
    for kind in TYPES:
        ref = manifest["categories"][kind]
        data = (ROOT / f"{kind}.jsonl.gz").read_bytes()
        raw = gzip.decompress(data)
        if sha(data) != ref["sha256"] or sha(raw) != ref["decoded_sha256"]:
            raise ValueError(f"{kind}: snapshot checksum mismatch")
        rows = [json.loads(line) for line in raw.splitlines()]
        paths = [row[0] for row in rows]
        if paths != sorted(set(paths)) or any(path_kind(p.split("/")) != kind for p in paths):
            raise ValueError(f"{kind}: duplicate or invalid path")
        if any(ref[key] != count for key, count in stats(rows).items()):
            raise ValueError(f"{kind}: manifest totals differ")
        catalog[kind] = rows
    return catalog


def show(rows, label):
    for path, official, body, appendix in rows:
        url = f"https://github.com/LawCodex/id/blob/{COMMIT}/{quote(path)}"
        print(url)
        if official:
            print(f"Official source link from LawCodex: {official}")
        if label is None:
            print(f"Candidate body headings: {len(body)}; after a detected appendix/explanation: {len(appendix)}")
        else:
            found = False
            for bucket, hits in (("body", body), ("appendix/explanation", appendix)):
                for p, line in hits:
                    if p == label.upper():
                        print(f"Pasal {p} ({bucket} candidate): {url}#L{line}")
                        found = True
            if not found:
                print("No recognized heading; that is not evidence the Pasal does not exist.")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--archive", type=Path, help="rebuild in memory from the pinned archive and compare")
    p.add_argument("--write", action="store_true", help="write a fresh generated snapshot; requires --archive")
    p.add_argument("--find", nargs=3, metavar=("KIND", "NUMBER", "YEAR"))
    p.add_argument("--pasal")
    args = p.parse_args()
    if args.pasal and not args.find:
        p.error("--pasal requires --find")
    if args.write and not args.archive:
        p.error("--write requires --archive")
    regenerated = pull(args.archive) if args.archive else None
    if args.write:
        write(regenerated)
    catalog = checked()
    if regenerated is not None and regenerated != catalog:
        raise ValueError("archive reproduction differs")
    if args.find:
        kind, number, year = args.find
        kind, number = kind.lower(), number.lstrip("0")
        if kind not in TYPES or not re.fullmatch(r"\d{4}", year) or not number.isascii() or not number.isdecimal():
            p.error("specify a catalog kind, numeric instrument number and four-digit year")
        if kind == "uud-1945":
            matches = [r for r in catalog[kind] if r[0] == "uud-1945/uud-1945.md"] if (number, year) == ("1945", "1945") else []
        else:
            prefix = f"{kind}/{year}/{kind}-{number}-{year}"
            matches = [r for r in catalog[kind] if r[0] == prefix + ".md" or r[0].startswith(prefix + "-")]
        if not matches:
            p.exit(1, "Not found in this snapshot.\n")
        show(matches, args.pasal)
    else:
        total = Counter()
        for k, rows in catalog.items():
            s = stats(rows)
            total.update(s)
            print(f"{k.upper()}: {s['instruments']} documents; {s['distinct_document_labels']} distinct document/Pasal labels")
        print(json.dumps(total, sort_keys=True))


if __name__ == "__main__":
    main()
