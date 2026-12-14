# Hukum Indonesia Lean

An open-source project indexing Indonesian legislation and compiling bounded, deterministic rules of Indonesian law into machine-checked Lean 4 models.

Every runnable rule is anchored to official promulgated sources, tested on boundary cases, and built to return an explicit `Unknown` rather than guess when facts, scope, or legal readings are missing.

## Why this exists

When people hear "compile the law in Lean," they usually picture software that takes a statute and a set of facts, applies the thresholds and exceptions, and prints a clause-backed answer. Most legal-code projects stop much earlier—parsing outlines and checking that citations point to real sections.

In [*what it would mean to compile the law*](https://michaelbommarito.com/blog/compiling-the-law/), Michael Bommarito separates those jobs into five levels so a citation linker is not mistaken for an executable legal engine.

Both a citation linker and an executable calculator are useful. Calling one the other just hides where translation bugs and open legal judgments live.

## Design principles

1. **Pin official sources, not scrapes.** Editorial consolidations drift. While sourcing the 2022 PPh balance slice, the Ministry of Finance's 1994 JDIH HTML printed `Pasal 25(5)` inside UU PPh Pasal 28(1)(f), whereas both the Ditjen PP enactment PDF and the 2023 SDSN Pajak consolidation print `Pasal 26(5)` ([source comparison](docs/pph-annual-balance.md)). Traces here cite amendment instruments directly and use consolidations only as cross-checks.
2. **Separate discovery from compiled coverage.** Indexing thousands of statutes is useful for lookup, not proof of executable coverage. Overlapping indexes are never summed together, and an indexed article never counts as a compiled rule.
3. **Make abstention a first-class answer.** Treating an unverified tax credit as Rp0, an out-of-scope year as "no tax," or overlapping statute versions as "pick the first one" produces clean output that is quietly wrong. Missing facts, unverified claims, and overlapping records surface as typed `Unknown` or `Abstention` states.
4. **A green build is not legal authority.** `lake build` proves that theorems follow from definitions in Lean's kernel (and `scripts/check_corpus.py` rejects `sorry`, `admit`, `axiom`, and `native_decide`). It does not resolve disputed facts, interpret open legal standards, or replace independent legal review.

## Architecture (Levels 0–4)

| Level | Focus | In this repo | Not claimed |
| --- | --- | --- | --- |
| **L0 — Source** | Official text, editions, provenance | **9,834** distinct [Ditjen PP catalog](docs/national-inventory.md) URLs, pinned SHA-256 digests, plus separate [Lexifina](docs/national-inventory.md) and [LawCodex](docs/lawcodex-index.md) discovery indexes | Complete national inventory, current law in force, or clean OCR |
| **L1 — Structure** | Hierarchies, amendments, citations | [UU 12/2011 hierarchy](HukumID/Legislation/Hierarchy.lean), [Pasal 8(1) → 7(1) reference lint](HukumID/Legislation/ReferenceLint.lean), **30** [UU HPP Pasal 2–3 amendment pointers](HukumID/Tax/HPPIndex.lean), and the [KUP Pasal 43A timeline](HukumID/Tax/KUP43AHistory.lean) | Validity of every regulation or substantive meaning |
| **L2 — Typed meaning** | Units, bounds, dates, evidence states | Whole-rupiah `PKP`, inclusive/exclusive brackets, WIB timestamps, half-open `Window` ranges, and typed evidence states | Full statute coverage or automatic extraction from prose |
| **L3 — Executable model** | Deterministic evaluation and proofs | Nine historical tax slices ([PPh Pasal 17](HukumID/Tax/PPh17.lean), [2022 PPh annual balance](HukumID/Tax/PPhAnnualBalance.lean), [KUP Pasal 3](HukumID/Tax/KUP3.lean), [dated KUP extensions](docs/kup-calendar.md), [output PPN](HukumID/Tax/PPN.lean), [monthly PPN balances](HukumID/Tax/PPNBalance.lean), [late PPN input credits](HukumID/Tax/PPNLateCredit.lean), [provisional shared-input allocation](HukumID/Tax/PPNSharedInput.lean), and [annual adjustment for a shared truck](HukumID/Tax/PPNSharedAdjustment.lean)) checked against source-derived fixtures | Current-year applicability, filing advice, or unmodeled exceptions |
| **L4 — Judgment & weight** | Disputed facts and legal authority | Explicit `Unknown` / `Abstention` outputs and clause traces so callers see every assumption | Legal authority, fact-finding, or independent legal review (**0** entries reviewed) |

## What works today

### Source inventories and structural checks (Levels 0–1)

- **Official catalog snapshot ([national inventory](docs/national-inventory.md)):** Captured 2026-12-09 WIB across 199 Ditjen PP pages—**9,834** distinct URLs across **9,844** rows (**1,928** UU, **201** Perppu, **5,018** PP, **2,687** Perpres), keeping 10 repeated paginated rows unmerged.
- **Discovery indexes:** Pinned snapshots of the Lexifina Indonesia archive (**6,978** instrument paths, **125,075** Pasal-shaped files) and [LawCodex](docs/lawcodex-index.md) (**9,797** documents, **181,000** distinct body Pasal labels). Kept separate from official totals because they overlap; LawCodex preserves repeated body headings (**9,102**) and separates Penjelasan/Lampiran headings (**102,296**).
- **Hierarchy & citation linting ([UU 12/2011, Pasal 7–8](HukumID/Legislation/Hierarchy.lean) · [ReferenceLint](HukumID/Legislation/ReferenceLint.lean)):** Models the seven statutory levels (`UUD 1945` to `Perda Kabupaten/Kota`, with `UU` and `Perppu` sharing a rank), proves strict ordering, and distinguishes `.targetNotInSnapshot` from `.targetOutsideCoverage`.
- **Amendment index ([UU HPP, Pasal 2–3](HukumID/Tax/HPPIndex.lean)):** All **30** numbered amendment instructions (**19** KUP, **11** PPh) with pinned PDF page pointers and contiguous-numbering proofs.
- **Point-in-time court overlay ([KUP Pasal 43A](HukumID/Tax/KUP43AHistory.lean)):** Selects the 2007 wording on 28 October 2021 and the HPP wording from 30 October. Minute-level lookups on 29 October abstain because the promulgation record gives only the day. The model retains the HPP text alongside Constitutional Court ruling **Putusan MK 83/PUU-XXI/2023** (13 February 2024, 14:54 WIB). Lean proves `select_requires_court_source`: any successful in-scope lookup at or after that timestamp must resolve uniquely to the court-conditioned edition.

### Executable historical tax rules (Levels 2–3)

- **PPh Pasal 17 schedule ([Model](HukumID/Tax/PPh17.lean) · [Trace](HukumID/Tax/PPh17Trace.lean)):** Full-year 2022 domestic individuals on nonnegative whole-rupiah PKP. Rounds down to whole thousands (`Pasal 17(4)`) and applies the five UU HPP marginal brackets (5%–35%). Proves monotonicity (`hppTax_monotone`), rounding bounds (`rounded_gap`), and trace equivalence (`trace_total`).
- **2022 PPh annual balance ([Case](HukumID/Tax/PPhAnnualBalance.lean) · [Arithmetic](HukumID/Tax/PPhAnnualBalanceRule.lean) · [Notes](docs/pph-annual-balance.md)):** Composes Pasal 17 with Pasal 28(1), 28A, and 29, replaying DJP's *Konsultan, Contoh 1* (Rp74,575,000 PKP → Rp5,186,250 tax → Rp3,038,250 shortfall after Rp2,148,000 verified credits). Proves exact trichotomy and rupiah conservation (`classify_conserves`).
- **KUP Pasal 3 filing period ([Model](HukumID/Tax/KUP3.lean)):** Covers [**3 of 20** citation leaves](docs/coverage.md#kup-pasal-3-coverage-scorecard) in UU 28/2007 (`(3)(b)`, `(3)(c)`, `(4)`): 3 months for individuals, 4 months for entities, plus up to 2 extra months for an externally verified extension notice (`extension_bounded`).
- **[2022 entity filing date](docs/kup-calendar.md)**. The ordinary deadline was Sunday, 30 April 2023. A verified first notice received that day and specifying 15 May gives a 15 May deadline. The two-month ceiling is 30 June.
- **[April 2010 output PPN](docs/lean-batches.md#batch-6-output-ppn-on-one-domestic-sale-of-goods)**. A PKP sells taxable goods domestically for Rp25,000,000 before PPN. The model reproduces the statutory example’s Rp2,500,000 output tax and abstains when the calculation would require fractional-rupiah rounding.
- **[May–June 2010 PPN balances](docs/lean-batches.md#batch-7-monthly-ppn-balances)**. The Pasal 9 example carries Rp2,500,000 from May into June. After offsetting June’s Rp1,000,000 shortfall, Rp1,500,000 carries to July. For mixed supplies, only input tax directly attributed to taxable supplies enters the credit.

- **[Late PPN input-credit window](docs/lean-batches.md#batch-8-later-period-ppn-input-credits)**. For an already-eligible, unclaimed July 2010 input credit, October is the last supported later period. November is outside that route; a corrected return is a separate question.

- **[Provisional shared PPN input](docs/lean-batches.md#batch-9-provisional-shared-ppn-input)**. A verified shared purchase has Rp20,000,000 of input PPN and a 70% qualifying forecast. Under the original PMK guideline, the initial credit is Rp14,000,000. The monthly balance command still rejects unallocated shared inputs.

- **[Annual adjustment for a shared truck](docs/lean-batches.md#batch-10-annual-ppn-adjustment-for-one-shared-truck)**. Replays the PMK’s 2011 truck example: recalculated annual credit of Rp3,000,000 versus Rp3,500,000 previously allocated to the year, a reduction of Rp500,000.

### Boundaries and abstention

- [Source.lean](HukumID/Source.lean) returns `.noMatch`, `.one`, or `.ambiguous` from `resolveAt`, so overlapping versions never silently fall back to list order.
- CLI tools exit with code `1` and a typed abstention message on out-of-scope years (`pph17 2023 0`), unverified or mismatched-year credits (`pphbalance ... verified 2021 ...`), or unverified/over-cap extensions (`kup3 entity unverified`, `kup3 entity verified 3`).
- Human judgment stays upstream: computing PKP from gross income and PTKP, determining credit eligibility, verifying extension notices, determining case-specific relief, and applying court standards. All **18** entries in [provisions.json](corpus/provisions.json) are `scoped` or `partial`, with **0** independently reviewed by a lawyer.

## Try it

Requires [Elan](https://github.com/leanprover/elan) and Python 3:

```sh
# Executable historical tax models (Level 3)
lake exe pph17 2022 60001000
lake exe pphbalance 2022 74575000 verified 2022 2148000
lake exe kup3 entity verified 2
lake exe kup3date 2022-12-31 verified 2023-04-30 2023-05-15
lake exe ppn 2010-04 ordinary 25000000
lake exe ppnbalance ordinary 2010-05 2000000 verified 4500000 next 2010-06 3000000 verified 2000000
lake exe ppnlate 2010-07 2010-10 yes yes yes
lake exe ppnshared 2011-02 verified-shared 20000000 70 100
lake exe ppnsharedadjust 2012-03 verified-truck 20000000 14000000 60 100

# Typed abstentions instead of silent defaults (exit code 1)
lake exe pph17 2023 0
lake exe pphbalance 2022 74575000 verified 2021 2148000
lake exe kup3 entity unverified

# Citation lint and offline discovery lookups (Levels 0–1)
lake exe lawlint
python3 scripts/national_index.py --find UU 7 2021
python3 scripts/lawcodex_index.py --find UU 7 2021 --pasal 43A

# Full offline verification suite (GitHub Actions is manual-only)
bash scripts/check.sh
```

To extract official PDF pages locally, follow the [OCRia-nano-1 workflow](docs/ocr.md).
It checks the source digest and produces page-linked drafts for comparison with the PDF.
The Lean build and offline checks do not require OCR software or model weights.

## Vision

Just as `mathlib` made mathematics machine-checkable piece by piece on top of Lean, Hukum Indonesia Lean aims to grow an open, auditable library for Indonesian law from the ground up:

1. **A versioned, source-anchored map (Levels 0–1)** tracking national legislation, regional law by province and kabupaten/kota, and binding MK/MA court decisions as separate overlays.
2. **A shared library of executable rules (Levels 2–3)** starting with deterministic tax and deadline rules, then connecting broader domains through cross-references—keeping disputed readings side by side as distinct models.
3. **Traceable, contestable outputs (Level 4 boundary)** so humans and AI agents get clause-level provenance, explicit assumptions, and open abstentions instead of opaque answers.

## Reading further

- [Compilation acceptance criteria](docs/compiling-law.md) — how Levels 0–4 gate what counts as compiled.
- [Coverage plan](docs/coverage.md) — corpus order, denominator rules, and clause acceptance standards.
- [Lean batch ledger](docs/lean-batches.md) — provenance, proof scope, and exclusions for implemented batches.
- [Legalese L4 annual balance](l4/README.md) — executable 2022 PPh mirror and local parity checks.
- [2022 PPh annual balance notes](docs/pph-annual-balance.md) — amendment history, SHA-256 digests, and DJP fixture figures.
- [Model boundaries](docs/model-boundaries.md) — dated evidence, tax bases, and transaction scope.
- [National instrument inventory](docs/national-inventory.md) and [LawCodex Pasal index](docs/lawcodex-index.md) — catalog counts and discovery snapshots.
- [License](LICENSE)
