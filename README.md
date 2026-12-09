# Hukum Indonesia Lean

Hukum Indonesia Lean is an open-source effort to index Indonesian legislation
and compile bounded, deterministic rules of Indonesian law into machine-checked
Lean 4 models. Each runnable rule is anchored to official promulgated sources,
checked on boundary cases, and designed to return an explicit `Unknown` rather
than guess when facts, scope, or legal readings are missing.

It is not a tax calculator, a current-law consolidation, or a claim to have
formalized the Indonesian statute book. Every modeled slice in this repository
is deliberately narrow, and no entry has recorded independent legal review yet.

## How I view compiling law

When people hear "compile the law in Lean," they usually picture software that
takes a statute and a set of facts, applies the thresholds and exceptions, and
prints an answer tied to the exact clauses behind it. Most large legal-code
projects stop much earlier, at parsing outlines and checking that citations
point to real sections. In
[*what it would mean to compile the law*](https://michaelbommarito.com/blog/compiling-the-law/),
Michael Bommarito separates those jobs into five distinct levels so a citation
linker is not mistaken for an executable legal engine.

His audit of Lexifina's U.S. release illustrates why that distinction matters:
across 302,443 sections, over two million typed rules, and over a million
checked references, Lean verified structural links while the operative clauses
stayed inside plain text strings, so 1,514 of 1,516 semantic flags came from an
LLM reading pass, 2 were mechanical, and 0 were proved in Lean. A linker is
genuinely useful, and an executable calculator is genuinely useful, but calling
one the other hides where translation bugs and open legal judgments live.

This repository is built around four convictions drawn from that split:

1. **Pin promulgated sources, not just scrapes.** Editorial consolidations and
   scraped copies are convenient for discovery, but they drift. While sourcing
   the 2022 PPh annual balance slice, comparing official copies of UU 10/1994
   turned up a real discrepancy: the Ministry of Finance's 1994 JDIH HTML
   transcription prints `Pasal 25(5)` inside UU PPh Pasal 28(1)(f), whereas
   both the Ditjen PP enactment PDF and the 2023 SDSN Pajak consolidation print
   `Pasal 26(5)` ([source comparison](docs/pph-annual-balance.md)). Traces here
   cite the underlying amendment instruments directly and treat consolidations
   as cross-checks.
2. **Keep discovery separate from executable coverage.** Indexing thousands of
   statutes tells you where to look, not what software can run. Overlapping
   indexes are never added together, and an indexed article never counts as a
   compiled rule.
3. **Make abstention a first-class answer.** Treating an unverified tax credit
   as Rp0, an unmodeled tax year as "no tax," or two overlapping statute
   versions as "take the first one in the list" produces clean output that is
   quietly wrong. Missing facts, unverified claims, out-of-scope periods, and
   overlapping records must surface as typed `Unknown` or `Abstention` states.
4. **Separate a green build from legal authority.** A passing `lake build`
   proves that theorems follow from definitions inside Lean's kernel (and
   `scripts/check_corpus.py` rejects any `sorry`, `admit`, `axiom`, or
   `native_decide`). It does not decide disputed facts, resolve open legal
   terms, or make a software reading binding on anyone.

| Level | What the layer checks | What lives in this repository | What it does not claim |
| --- | --- | --- | --- |
| **L0 — Source** | Official promulgated text, editions, and provenance | Snapshot of **9,834** distinct [Ditjen PP catalog](docs/national-inventory.md) URLs, pinned SHA-256 digests for official PDFs and HTML copies, plus separate [Lexifina](docs/national-inventory.md) and [LawCodex](docs/lawcodex-index.md) discovery indexes | Complete national inventory, current law in force, or clean OCR |
| **L1 — Structure** | Outline trees, amendment links, and cross-references | [UU 12/2011 hierarchy](HukumID/Legislation/Hierarchy.lean), [Pasal 8(1) → Pasal 7(1) reference check](HukumID/Legislation/ReferenceLint.lean), **30** [UU HPP Pasal 2–3 amendment pointers](HukumID/Tax/HPPIndex.lean), and the [KUP Pasal 43A source timeline](HukumID/Tax/KUP43AHistory.lean) | Validity of every regulation, conflict resolution, or substantive meaning |
| **L2 — Typed meaning** | Units, amounts, comparators, dates, and defined scopes | Whole-rupiah `PKP`, inclusive/exclusive bracket bounds, WIB timestamps, half-open `Window` ranges, and typed evidence states | Full coverage of any statute or automatic extraction from prose |
| **L3 — Executable model** | Deterministic evaluation, boundary cases, and formal proofs | Three runnable historical tax slices ([PPh Pasal 17](HukumID/Tax/PPh17.lean), [2022 PPh annual balance](HukumID/Tax/PPhAnnualBalance.lean), [KUP Pasal 3](HukumID/Tax/KUP3.lean)) checked against source-derived fixtures | Current-year applicability, filing advice, or unmodeled exceptions |
| **L4 — Judgment & weight** | Disputed facts, open legal terms, and institutional authority | Explicit `Unknown` / `Abstention` outputs and clause traces so callers see every assumption | Legal authority, fact-finding, or independent legal review (**0** entries reviewed) |

## Vision

Mathematics did not become machine-checkable because Lean's kernel existed on
its own; it became machine-checkable because contributors built and reviewed
`mathlib` on top of it piece by piece. The long-term vision for Hukum Indonesia
Lean is an open, auditable counterpart for Indonesian law, growing from the
ground up in three layers:

1. **A versioned, source-anchored map of Indonesian law (Levels 0–1).** Dated
   inventories with frozen denominators that track national legislation
   (UUD 1945, UU/Perppu, PP, Perpres, and Article 8 ministerial and agency
   instruments), regional law separately by province and kabupaten/kota (with
   no national default when local source data is missing), and binding
   Constitutional Court (MK) and Supreme Court (MA) decisions as separately
   versioned overlays. Every entry ties back to official promulgated sources
   (JDIH BPK, Ditjen PP, Kemenkeu/DJP, MK/MA, and local JDIH) with retrieval
   dates and checksums.
2. **A shared library of executable, lawyer-reviewable rules (Levels 2–3).**
   Built one bounded rule family at a time, starting where law is genuinely
   mathematical and deterministic: national taxes (PPh schedules and balances,
   KUP filing deadlines and calendar arithmetic, PPN/PPnBM, withholding and final
   regimes), regional HKPD taxes, and statutory deadlines. Later domains (civil,
   commercial, labor, administrative, and procedural law) connect through
   cross-references rather than copy-pasted rules, and disputed readings live
   side by side as distinct models rather than silent guesses.
3. **Traceable, contestable outputs for humans and AI (Level 4 boundary).** As
   software and AI agents increasingly touch compliance, accounting, and legal
   workflows, opaque answers are a liability. Every executable result here
   should put the governing source edition, exact clauses, supplied facts, and
   explicit assumptions on the table, and abstain openly when facts are missing,
   versions overlap, or a legal standard requires human judgment, so a taxpayer,
   lawyer, or court can inspect and challenge every step. Independent legal
   review stays tracked separately from build status.

The [coverage plan](docs/coverage.md) and
[model boundaries](docs/model-boundaries.md) lay out the concrete sequence for
growing from today's narrow historical slices into KUP calendar dates, explicit
version-conflict rules, bounded PPN transactions, and a dated coverage
scorecard.

## What works today

### Source inventories and structural checks (Levels 0–1)

- **Official catalog snapshot ([national inventory](docs/national-inventory.md)).**
  Captured on 2026-12-09 WIB across 199 Ditjen PP listing pages: **9,834**
  distinct detail URLs across **9,844** catalog-reported rows (**1,928** UU,
  **201** Perppu, **5,018** PP, and **2,687** Perpres), keeping 10 repeated
  paginated rows unmerged rather than inventing ten extra laws or ten
  omissions.
- **Separate discovery indexes.** The pinned Lexifina Indonesia archive
  (**6,978** instrument paths pointing to **125,075** Pasal-shaped files) and
  the pinned [LawCodex index](docs/lawcodex-index.md) (**9,797** documents and
  **181,000** distinct body document/Pasal labels across **190,102** heading
  occurrences) stay separate from the official totals because they overlap. The
  LawCodex indexer preserves **9,102** repeated body headings and separates
  **102,296** Penjelasan or Lampiran occurrences rather than silently picking
  one line, because an Indonesian amending law prints another law's articles
  inside its own text.
- **Hierarchy and citation linting ([UU 12/2011, Pasal 7–8](HukumID/Legislation/Hierarchy.lean) · [Reference check](HukumID/Legislation/ReferenceLint.lean)).**
  Encodes the seven statutory levels from `UUD 1945` to `Perda Kabupaten/Kota`
  (with `UU` and `Perppu` sharing one rank), proves strict ordering, models the
  Pasal 8(2) recognition criterion (`orderedByHigher ∨ basedOnAuthority`), and
  verifies a transcribed citation from Pasal 8(1) to Pasal 7(1). The linter
  separates `.targetNotInSnapshot` (missing inside a complete scope) from
  `.targetOutsideCoverage` (unindexed) instead of flagging every unindexed
  target as a drafting fault.
- **Amendment index ([UU HPP, Pasal 2–3](HukumID/Tax/HPPIndex.lean)).**
  Generated Lean records for all **30** numbered amendment instructions (**19**
  for KUP and **11** for PPh) with pinned PDF page pointers, verified for
  contiguous numbering.
- **Point-in-time court overlay ([KUP Pasal 43A](HukumID/Tax/KUP43AHistory.lean)).**
  Tracks the UU HPP text (promulgated 29 October 2021; dataset starts on 30
  October 2021 so it never invents an intraday hour) separately from
  Constitutional Court ruling **Putusan MK 83/PUU-XXI/2023** (public
  pronouncement completed on 13 February 2024 at 14:54 WIB). Lean proves
  `select_requires_court_source`: any successful in-scope lookup at or after
  14:54 WIB on 13 February 2024 must resolve uniquely to the court-conditioned
  edition and cannot fall back to the unconditioned HPP text, even against a
  modified input list.

### Executable historical tax rules (Levels 2–3)

- **PPh Pasal 17 schedule ([Model](HukumID/Tax/PPh17.lean) · [Trace](HukumID/Tax/PPh17Trace.lean)).**
  Covers full-year 2022 ordinary domestic individuals on already-determined,
  nonnegative whole-rupiah PKP. Rounds PKP down to whole thousands
  (`Pasal 17(4)`) and applies the five UU HPP marginal brackets (5%, 15%, 25%,
  30%, and 35%). On Rp60,001,000, the model taxes Rp60,000,000 at 5% and
  Rp1,000 at 15% for **Rp3,000,150**, citing UU HPP PDF pages 56, 57, and 103.
  Evaluator and trace share the same tranche function (`trace_total`), and Lean
  proves monotonicity (`hppTax_monotone`) and rounding bounds (`rounded_gap`).
- **2022 PPh annual balance ([Case](HukumID/Tax/PPhAnnualBalance.lean) · [Arithmetic](HukumID/Tax/PPhAnnualBalanceRule.lean) · [Notes](docs/pph-annual-balance.md)).**
  Composes Pasal 17 with Pasal 28(1) (UU 10/1994), Pasal 28A (UU 10/1994), and
  Pasal 29 (UU 36/2008), cross-checked against Perppu 2/2022 and the 2023 SDSN
  Pajak. Replays DJP's published *Konsultan, Contoh 1* figures: Rp74,575,000
  PKP yields Rp5,186,250 scheduled tax, and subtracting Rp2,148,000 of verified
  same-year eligible credits leaves a **Rp3,038,250 shortfall**. Lean proves
  exact trichotomy and whole-rupiah conservation (`classify_conserves`), with
  fixtures at equality and one rupiah on either side (`Rp5,186,249`,
  `Rp5,186,250`, `Rp5,186,251`).
- **KUP Pasal 3 annual filing period ([Model](HukumID/Tax/KUP3.lean)).**
  Covers **3 of 20** citation leaves of KUP Pasal 3 in UU 28/2007 (`(3)(b)`,
  `(3)(c)`, and `(4)`): three months after year-end for individuals, four
  months for entities, plus up to two extra months only for an externally
  verified extension notice. An entity with a verified two-month extension gets
  **6 months after year-end**, and Lean proves `extension_bounded`.

### Explicit abstention and current boundaries

- [Source.lean](HukumID/Source.lean) defines `resolveAt` to return `.noMatch`,
  `.one`, or `.ambiguous`, so overlapping versions never silently resolve by
  list order.
- `pphbalance` accepts `verified 2022 0` as a valid zero-rupiah total, while
  omitted credits, `unverified`, or a mismatched credit year (`verified 2021`)
  each exit with status `1` and a distinct abstention message.
- `pph17 2023 0` returns `unsupportedTaxYear` (a software scope boundary, not a
  claim that the statute expired), `kup3 entity unverified` abstains rather
  than assuming no extension, and `kup3 entity verified 3` rejects extensions
  above the statutory two-month cap.
- Every executable model sits downstream of human facts and legal judgment:
  computing PKP from gross income and PTKP, determining taxpayer regime or
  credit eligibility, verifying an extension notice under KUP Pasal 3(5),
  turning months into calendar dates across holidays, or deciding whether an
  official act is coercive under Putusan MK 83/PUU-XXI/2023. All **7** entries
  in [provisions.json](corpus/provisions.json) are marked `scoped` or
  `partial`, and **0** have recorded independent legal review.

## Try it

Install [Elan](https://github.com/leanprover/elan) and Python 3, then run any
command from the repository root:

```sh
# Executable historical tax models (Level 3)
lake exe pph17 2022 60001000
lake exe pphbalance 2022 74575000 verified 2022 2148000
lake exe kup3 entity verified 2

# Typed abstentions instead of silent defaults (exit code 1)
lake exe pph17 2023 0
lake exe pphbalance 2022 74575000 verified 2021 2148000
lake exe kup3 entity unverified

# Structural citation lint and offline discovery lookups (Levels 0–1)
lake exe lawlint
python3 scripts/national_index.py --find UU 7 2021
python3 scripts/lawcodex_index.py --find UU 7 2021 --pasal 43A

# Full offline verification suite (GitHub Actions is manual-only)
bash scripts/check.sh
```

## Reading further

- [Compilation acceptance criteria](docs/compiling-law.md) — how Levels 0–4 gate
  what may be called compiled in this repo.
- [Coverage plan](docs/coverage.md) — corpus order, denominator rules, and
  clause acceptance standards.
- [Lean batch ledger](docs/lean-batches.md) — provenance, proof scope, and
  exclusions for all four implemented batches.
- [2022 PPh annual balance notes](docs/pph-annual-balance.md) — amendment
  history, SHA-256 digests, and DJP fixture figures.
- [Model boundaries](docs/model-boundaries.md) — reusable patterns and the next
  planned slices (KUP calendar dates, version conflicts, and bounded PPN).
- [National instrument inventory](docs/national-inventory.md) and
  [LawCodex Pasal index](docs/lawcodex-index.md) — official catalog counts and
  separate discovery snapshots.
- [License](LICENSE)

For now, the repository holds wide discovery indexes on the bottom rungs and a
small, tested core of historical tax arithmetic above them. The work ahead is
turning that scaffold into a dated coverage scorecard and growing the library
one bounded, source-pinned rule family at a time without blurring the line
between a green build and legal review.
