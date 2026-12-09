# National instrument inventory

This is the source and structure layer of the [compilation guidelines](compiling-law.md). Inclusion means a catalog URL or an as-enacted discovery path was found. It says nothing about legal force, correctness of a transcription, current consolidation, or executable coverage.

## Official catalog snapshot

Captured 2026-12-09 WIB from the public [Ditjen PP catalog](https://www.peraturan.go.id/). Each file contains deduplicated detail-page paths. The [manifest](../corpus/national/official-catalog.json) stores the per-category paginator denominator, request pattern, and SHA-256 of each fetched page in page order.

| Category | Distinct detail URLs | Catalog-reported listing rows |
|---|---:|---:|
| [UU](https://www.peraturan.go.id/uu) | 1,928 | 1,931 |
| [Perppu](https://www.peraturan.go.id/perppu) | 201 | 201 |
| [PP](https://www.peraturan.go.id/pp) | 5,018 | 5,021 |
| [Perpres](https://www.peraturan.go.id/perpres) | 2,687 | 2,691 |
| Total | 9,834 | 9,844 |

All 199 listing pages were fetched. Ten repeated rows across the captured pages were not treated as ten distinct instruments or ten proven omissions; page ordering can change between requests. The denominator is the portal's listed rows, not all Indonesian laws or even all laws currently in force. We did not read each detail page or reconcile revisions and revocations. Spot checks of actual detail pages: [UU HPP](https://www.peraturan.go.id/id/uu-no-7-tahun-2021), [KUHP](https://www.peraturan.go.id/id/uu-no-1-tahun-2023), [Perppu Cipta Kerja](https://www.peraturan.go.id/id/perppu-no-2-tahun-2022), [PP PPh](https://www.peraturan.go.id/id/pp-no-55-tahun-2022), and [Perpres Satu Data Indonesia](https://www.peraturan.go.id/id/perpres-no-39-tahun-2019). These are identity checks, not independent legal review.

## As-enacted discovery index

[The pinned Lexifina archive](https://github.com/lexifina/indonesia-law/tree/0133da6dc4bbc15a008692f740f9e5bd5d4b6fd4) supplies candidate locations for source text: 1,288 UU, 108 Perppu, 3,464 PP, 2,033 Perpres, 84 UU Darurat, and one UUD 1945 entry. The 6,978 paths point to 125,075 upstream files named like Pasal articles. We indexed paths and counts, not article text. A file count does not measure the number of complete provisions and is not a correctness check. This secondary snapshot overlaps with the official directory; its totals must not be added to the official totals. Names and dates may need verification against promulgated documents.

```sh
python3 scripts/national_index.py --find UU 7 2021
python3 scripts/national_index.py --find PP 55 2022
python3 scripts/national_index.py
python3 scripts/catalog_inventory.py
bash scripts/check.sh
```

The lookup returns a catalog URL when its exact identifier is captured and a pinned upstream path when available. An absent lookup is not proof that the instrument does not exist. `national_index.py --archive FILE` recomputes the discovery snapshot from the archive once its checksum matches. For a new official capture, save listing HTML as `KIND-PAGE.html` and pass the directory, retrieval date, and categories to `catalog_inventory.py --from-pages`. Routine checks are offline and GitHub Actions remains manual-only.

Not yet covered by this denominator: TAP MPR, ministerial and agency instruments, provincial and local rules, court decisions, and customary law. Keep those inventories and modern applicability separate from this discovery snapshot. The number of Lean-modeled provision groups is unchanged.
