# LawCodex Pasal discovery index

This is a pinned, offline index of **candidate Pasal headings**, not a legal corpus in force. Upstream: [LawCodex Indonesia as enacted](https://github.com/LawCodex/id/tree/d79037f9415ecd5507ac89e99d44224f2de14915). The generated index stores path, official-source URL as supplied by upstream, normalized label, and Markdown line number. It does not copy legislative text or upstream status and amendment assertions.

| Corpus category | Upstream documents | Distinct document/Pasal labels in candidate body |
|---|---:|---:|
| UUD 1945, including separate editions/amendments | 6 | 189 |
| UU | 1,922 | 46,811 |
| UU Darurat | 174 | 1,724 |
| Perppu | 164 | 2,122 |
| PP | 5,004 | 88,979 |
| Perpres | 2,527 | 41,175 |
| Total | 9,797 | 181,000 |

The matcher recognized 190,102 standalone body heading occurrences across 9,743 documents. It preserves 9,102 repeated occurrences rather than silently picking one. A further 102,296 occurrences after a detected Penjelasan or Lampiran heading are separately searchable. The split is heuristic; some files have no detectable boundary. OCR corruptions, inline headings, attachments, and article labels quoted inside amendments prevent this from being an authoritative count. For example, HPP mentions both the main law's articles and articles of KUP/PPh printed inside amendments. A document/Pasal label is not a globally unique provision ID or an independently verified norm. HPP Pasal 2 angka 13's nested KUP Pasal 43A is separately verifiable in [the official HPP PDF](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=28).

```sh
python3 scripts/lawcodex_index.py --find UU 7 2021 --pasal 43A
python3 scripts/lawcodex_index.py --find UU 28 2007 --pasal 3
python3 scripts/lawcodex_index.py
```

The lookup returns all matching occurrences with links to pinned source lines and separately prints the official-source URL stored in upstream metadata. No recognized heading is not proof of absence. Use the [national inventory](national-inventory.md) for official catalog totals, not this index. The official catalog, Lexifina, and LawCodex overlap; do not add their counts.

The [manifest](../corpus/lawcodex/manifest.json) pins the archive hash and generated data hashes. To reproduce, download the [pinned archive](https://codeload.github.com/LawCodex/id/tar.gz/d79037f9415ecd5507ac89e99d44224f2de14915) and run `python3 scripts/lawcodex_index.py --archive FILE`. Routine validation reads local data only.

## First denominator example

For a coverage score, freeze one official edition and count stable citation leaves. In [KUP Pasal 3 as published in UU 28/2007](https://www.peraturan.go.id/files/uu28-2007.pdf#page=10), there are 15 ayat, or 20 citation leaves when the letters under (3) and (7) replace those two parent nodes. The existing KUP batch has scoped executable behavior in **3 of 20**: (3)(b), (3)(c), and (4). This is a measure of touched citation leaves for that historical article only; the model does not determine whether an extension notice qualifies. It is not a percentage of KUP or Indonesian law as a whole.
