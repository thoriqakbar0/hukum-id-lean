# Hukum Indonesia Lean

I’ve been implementing bits of Indonesian law in Lean 4. I’d like to be able to follow a calculation of my income tax all the way back to the text of the law.

Here’s a small difficulty I ran into doing what amounts to a single subtraction.

Having worked out the tax for a year I need to deduct what I’ve already paid, whether in instalments or by way of tax withheld by people paying me. I have a field for the sum of these credits. What do I put in it if the user leaves it blank?

There’s a fairly expensive difference between the two meanings of a blank here.

My test case is *Konsultan, Contoh 1*, a worked example published by the Indonesian tax office for a consultant in 2022. I’ve started part way through the example with the Penghasilan Kena Pajak (PKP, taxable income) already calculated for me at Rp74,575,000.

Of this, Rp60 million is taxed at 5% (Rp3 million) and the remaining Rp14,575,000 at 15% (Rp2,186,250), making Rp5,186,250 in all.

If I deduct the Rp2,148,000 given in the example I’m left with Rp3,038,250. Had I initialised my field to zero and neglected to fill in the box, I’d have charged the consultant another Rp2,148,000 for tax already paid.

Try the two `pphbalance` commands below. In the second I’ve supplied the right amount for the wrong year. I’m rather pleased to get an error in that case.

## Why this exists

If you find an article in the index, how much of it can you actually run? I’ve found Michael Bommarito’s five levels in [*what it would mean to compile the law*](https://michaelbommarito.com/blog/compiling-the-law/) useful for answering that question. You can do a great deal of work getting a citation to point to the right paragraph and still have the whole business of translating that paragraph into a calculation ahead of you.

## Design principles

I had some difficulty even establishing which article to read.

For instance there’s a reference in Pasal 28 ayat (1) huruf f, dealing with tax credits, which reads **Pasal 25(5)** in the Ministry of Finance’s HTML transcription of the 1994 amendment and **Pasal 26(5)** in the PDF of the enacted law. Out of curiosity I looked in a third place, the ministry’s 2023 SDSN Pajak compilation, where it’s also **26**.

Which of the two I pick will make absolutely no difference to my ability to reproduce the department’s answer above. I’ve rather neatly sidestepped the whole question by taking the sum of the credits as an argument to the program.

I’ve tried to make it possible to retrace my steps in [the accompanying notes](docs/pph-annual-balance.md). I cite the amendments themselves and use the consolidations to check my work.

| Check | What I can infer |
| --- | --- |
| Index hit | I’ve found a provision. I don’t add overlapping indexes together or count a hit as an executable rule. |
| `lake build` | Lean’s kernel checks the theorems against my definitions. The reading of the law and the facts still need independent review. |
| `scripts/check_corpus.py` | Rejects `sorry`, `admit`, `axiom` and `native_decide`. |

## Architecture (Levels 0–4)

| Level | Focus | In this repo | Not claimed |
| --- | --- | --- | --- |
| **L0 — Source** | Official text, editions, provenance | **9,834** distinct [Ditjen PP catalog](docs/national-inventory.md) URLs, pinned SHA-256 digests, plus separate [Lexifina](docs/national-inventory.md) and [LawCodex](docs/lawcodex-index.md) discovery indexes | Complete national inventory, current law in force, or clean OCR |
| **L1 — Structure** | Hierarchies, amendments, citations | [UU 12/2011 hierarchy](HukumID/Legislation/Hierarchy.lean), [Pasal 8(1) → 7(1) reference lint](HukumID/Legislation/ReferenceLint.lean), **30** [UU HPP Pasal 2–3 amendment pointers](HukumID/Tax/HPPIndex.lean), and the [KUP Pasal 43A timeline](HukumID/Tax/KUP43AHistory.lean) | Validity of every regulation or substantive meaning |
| **L2 — Typed meaning** | Units, bounds, dates, evidence states | Whole-rupiah `PKP`, inclusive/exclusive brackets, WIB timestamps, half-open `Window` ranges, and typed evidence states | Full statute coverage or automatic extraction from prose |
| **L3 — Executable model** | Deterministic evaluation and proofs | Six historical tax slices ([PPh Pasal 17](HukumID/Tax/PPh17.lean), [2022 PPh annual balance](HukumID/Tax/PPhAnnualBalance.lean), [KUP Pasal 3](HukumID/Tax/KUP3.lean), [dated KUP extensions](docs/kup-calendar.md), [output PPN](HukumID/Tax/PPN.lean), and [monthly PPN balances](HukumID/Tax/PPNBalance.lean)) checked against source-derived fixtures | Current-year applicability, filing advice, or unmodeled exceptions |
| **L4 — Judgment & weight** | Disputed facts and legal authority | Explicit `Unknown` / `Abstention` outputs and clause traces so callers see every assumption | Legal authority, fact-finding, or independent legal review (**0** entries reviewed) |

## What works today

### Source inventories and structural checks (Levels 0–1)

| Reference | Coverage and limits |
| --- | --- |
| Official catalog snapshot ([national inventory](docs/national-inventory.md)) | Captured 2026-12-09 WIB across 199 Ditjen PP pages—**9,834** distinct URLs across **9,844** rows (**1,928** UU, **201** Perppu, **5,018** PP, **2,687** Perpres), keeping 10 repeated paginated rows unmerged. |
| Discovery indexes | Pinned snapshots of the Lexifina Indonesia archive (**6,978** instrument paths, **125,075** Pasal-shaped files) and [LawCodex](docs/lawcodex-index.md) (**9,797** documents, **181,000** distinct body Pasal labels). Kept separate from official totals because they overlap; LawCodex preserves repeated body headings (**9,102**) and separates Penjelasan/Lampiran headings (**102,296**). |
| Hierarchy & citation linting ([UU 12/2011, Pasal 7–8](HukumID/Legislation/Hierarchy.lean) · [ReferenceLint](HukumID/Legislation/ReferenceLint.lean)) | Models the seven statutory levels (`UUD 1945` to `Perda Kabupaten/Kota`, with `UU` and `Perppu` sharing a rank), proves strict ordering, and distinguishes `.targetNotInSnapshot` from `.targetOutsideCoverage`. |
| Amendment index ([UU HPP, Pasal 2–3](HukumID/Tax/HPPIndex.lean)) | All **30** numbered amendment instructions (**19** KUP, **11** PPh) with pinned PDF page pointers and contiguous-numbering proofs. |
| Point-in-time court overlay ([KUP Pasal 43A](HukumID/Tax/KUP43AHistory.lean)) | Selects the 2007 wording on 28 October 2021 and the HPP wording from 30 October. Minute-level lookups on 29 October abstain because the promulgation record gives only the day. The model retains the HPP text alongside Constitutional Court ruling **Putusan MK 83/PUU-XXI/2023** (13 February 2024, 14:54 WIB). Lean proves `select_requires_court_source`: any successful in-scope lookup at or after that timestamp must resolve uniquely to the court-conditioned edition. |

### Executable historical tax rules (Levels 2–3)

| Reference | Coverage and limits |
| --- | --- |
| PPh Pasal 17 schedule ([Model](HukumID/Tax/PPh17.lean) · [Trace](HukumID/Tax/PPh17Trace.lean)) | Full-year 2022 domestic individuals on nonnegative whole-rupiah PKP. Rounds down to whole thousands (`Pasal 17(4)`) and applies the five UU HPP marginal brackets (5%–35%). Proves monotonicity (`hppTax_monotone`), rounding bounds (`rounded_gap`), and trace equivalence (`trace_total`). |
| 2022 PPh annual balance ([Case](HukumID/Tax/PPhAnnualBalance.lean) · [Arithmetic](HukumID/Tax/PPhAnnualBalanceRule.lean) · [Notes](docs/pph-annual-balance.md)) | Composes Pasal 17 with Pasal 28(1), 28A, and 29, replaying DJP's *Konsultan, Contoh 1* (Rp74,575,000 PKP → Rp5,186,250 tax → Rp3,038,250 shortfall after Rp2,148,000 verified credits). Proves exact trichotomy and rupiah conservation (`classify_conserves`). |
| KUP Pasal 3 filing period ([Model](HukumID/Tax/KUP3.lean)) | Covers [**3 of 20** citation leaves](docs/coverage.md#kup-pasal-3-coverage-scorecard) in UU 28/2007 (`(3)(b)`, `(3)(c)`, `(4)`): 3 months for individuals, 4 months for entities, plus up to 2 extra months for an externally verified extension notice (`extension_bounded`). |
| [2022 entity filing date](docs/kup-calendar.md) | The ordinary deadline was Sunday, 30 April 2023. A verified first notice received that day and specifying 15 May gives a 15 May deadline. The two-month ceiling is 30 June. |
| [April 2010 output PPN](docs/lean-batches.md#batch-6-output-ppn-on-one-domestic-sale-of-goods) | A PKP sells taxable goods domestically for Rp25,000,000 before PPN. The model reproduces the statutory example’s Rp2,500,000 output tax and abstains when the calculation would require fractional-rupiah rounding. |
| [May–June 2010 PPN balances](docs/lean-batches.md#batch-7-monthly-ppn-balances) | The Pasal 9 example carries Rp2,500,000 from May into June. After offsetting June’s Rp1,000,000 shortfall, Rp1,500,000 carries to July. For mixed supplies, only input tax directly attributed to taxable supplies enters the credit. |

### Boundaries and abstention

In case you’re wondering how my program verified those payments, have another look at the first balance calculation in the example below. I typed `verified` myself.

What I’ve proved in Lean is that for any two whole amounts of rupiah in the tax and credit columns I can recover the larger by adding the balance to the smaller. If I’ve underpaid, adding the shortfall to my credits gives me the tax. If I’ve overpaid, adding the excess to the tax gives me my credits. If they agree the balance is zero.

I have no corresponding assurance about which payments I’m entitled to include. Nor would I like to find that the answer depended on which order I’d entered two editions of a law in a list. Have a look at `resolveAt` in [Source.lean](HukumID/Source.lean). In addition to `.noMatch` and `.one` I’ve had to allow for `.ambiguous`.

Here are some ways of getting an explanation and exit status `1` out of the command line programs.

| What I supplied | Example |
| --- | --- |
| A year I haven’t covered | `pph17 2023 0` |
| An unverified credit or one for the wrong year | `pphbalance ... verified 2021 ...` |
| An unverified extension or one over the limit | `kup3 entity unverified`, `kup3 entity verified 3` |

I’ve started part way through the consultant’s return. I still need someone to work out PKP from gross income and PTKP, establish eligibility for credits, check notices and decide questions of relief and court standards. If you look in [provisions.json](corpus/provisions.json) you’ll find 13 entries, all of them either `scoped` or `partial`. I haven’t had any of them independently reviewed by a lawyer.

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

If you’re after the text of a particular page you can follow [my notes on OCRia-nano-1](docs/ocr.md). You get a page reference with each draft and a check on the digest of the source. I’ve kept the OCR software and weights out of the requirements for building the Lean files and running the offline checks.

## Vision

I’d like to be able to say, in the middle of working out what I owe for 2022, that I’ve already dealt with Pasal 17 and needn’t go through the whole business of reading it again. Better still, somebody else might have dealt with it for me. That’s the bit of `mathlib` I’m envious of.

| Level | What I’d like to have |
| --- | --- |
| 0–1 | Dated national sources, regional law by province and kabupaten/kota, and separate overlays for binding MK and MA decisions |
| 2–3 | Reusable calculations for tax and deadlines, linked across domains, with competing readings kept side by side |
| 4 | A way for a reader or an agent to follow each answer to the clause, check the assumptions and see where the calculation stopped |

## Reading further

| Further reading | What’s there |
| --- | --- |
| [Compilation acceptance criteria](docs/compiling-law.md) | how Levels 0–4 gate what counts as compiled. |
| [Coverage plan](docs/coverage.md) | corpus order, denominator rules, and clause acceptance standards. |
| [Lean batch ledger](docs/lean-batches.md) | provenance, proof scope, and exclusions for implemented batches. |
| [Legalese L4 annual balance](l4/README.md) | executable 2022 PPh mirror and local parity checks. |
| [2022 PPh annual balance notes](docs/pph-annual-balance.md) | amendment history, SHA-256 digests, and DJP fixture figures. |
| [Model boundaries](docs/model-boundaries.md) | dated evidence, tax bases, and transaction scope. |
| [National instrument inventory](docs/national-inventory.md) and [LawCodex Pasal index](docs/lawcodex-index.md) | catalog counts and discovery snapshots. |
| [License](LICENSE) | Terms |
