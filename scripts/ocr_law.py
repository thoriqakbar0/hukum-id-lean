"""Make an unreviewed, page-linked local transcript of a pinned law PDF."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path
from urllib.parse import urlsplit


def extract(manifest, pdf, pages):
    source = manifest["source"]
    if not all(isinstance(source[k], str) and source[k].strip()
               for k in ("instrument", "edition", "url", "sha256")):
        raise ValueError("incomplete source record")
    url = urlsplit(source["url"])
    if url.scheme != "https" or not url.hostname or url.fragment:
        raise ValueError("expected an HTTPS source URL without a page fragment")
    if hashlib.sha256(pdf).hexdigest() != source["sha256"]:
        raise ValueError("PDF SHA-256 mismatch")
    if not pdf.startswith(b"%PDF-"):
        raise ValueError("expected a PDF")
    if not pages or min(pages) < 1 or sorted(set(pages)) != pages:
        raise ValueError("specify distinct, increasing PDF page numbers starting at 1 or higher")

    version = subprocess.check_output(["lit", "--version"], text=True).strip()
    installed = subprocess.check_output(["lit", "models", "list"], text=True)
    models = [line.split()[0] for line in installed.splitlines() if line.startswith("ocria-nano@")]
    if len(models) != 1:
        raise ValueError("expected one local OCRia package, see docs/ocr.md")
    # Pass exactly the bytes checked above. LiteParse's default can fall back to Tesseract.
    raw = subprocess.check_output([
        "lit", "parse", "-", "--ocr-backend", "ocria-nano", "--quiet",
        "--format", "json", "--extract-blocks", "--num-workers", "2",
        "--target-pages", ",".join(map(str, pages)),
    ], input=pdf)
    result = json.loads(raw)
    if [row["page"] for row in result["pages"]] != pages:
        raise ValueError("LiteParse returned different PDF pages than requested")
    for row in result["pages"]:
        if row.get("error") or not isinstance(row.get("text"), str) or not row["text"].strip():
            raise ValueError(f"missing text or extraction error on PDF page {row['page']}")
    return {
        "status": "unreviewed", "source": source, "parser": version, "model": models[0],
        "total_pages": result["total_pages"], "pages": result["pages"],
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path, help="JSON with a pinned source record")
    parser.add_argument("pdf", type=Path, help="local copy of that edition")
    parser.add_argument("--pages", nargs="+", type=int, help="1-based PDF pages (default: manifest pages)")
    parser.add_argument("--out", type=Path, required=True, help="new directory for local review")
    args = parser.parse_args()
    try:
        manifest = json.loads(args.manifest.read_text(encoding="utf-8"))
        labels = manifest.get("pages", {})
        pages = args.pages or sorted(map(int, labels))
        if args.out.exists():
            raise ValueError(f"{args.out} already exists, choose a new review directory")
        review = extract(manifest, args.pdf.read_bytes(), pages)
        source = review["source"]
        lines = [
            "UNREVIEWED extraction. Compare each page with the official PDF.",
            f"{source['instrument']} — {source['edition']}", source["sha256"],
            f"{review['parser']} / {review['model']}",
        ]
        for row in review["pages"]:
            page = row["page"]
            lines.extend(["", f"{source['url']}#page={page}", labels.get(str(page), ""), row["text"]])
        args.out.mkdir(parents=True)
        (args.out / "review.json").write_text(json.dumps(review, ensure_ascii=False) + "\n", encoding="utf-8")
        (args.out / "review.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    except (OSError, ValueError, KeyError, TypeError, AttributeError, subprocess.CalledProcessError) as exc:
        parser.error(f"{exc} (see docs/ocr.md for setup and source checks)")
    print(f"{len(pages)} unreviewed pages in {args.out}")


if __name__ == "__main__":
    main()
