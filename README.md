# Hukum ID Lean

An article-by-article Lean 4 formalization of Indonesian law, starting with legislation and tax. The goal is a versioned, auditable corpus, not an unreviewed translation or a tax calculator.

**Lean model coverage: 30 HPP amendment instructions indexed, 7 provision groups modeled (all partial or scoped), no independent legal review recorded.** Nothing here is represented as a complete statute, authoritative interpretation, or filing recommendation. Lean checks what follows from the model; it does not check whether the interpretation, source consolidation, or taxpayer facts are legally correct.

| Initial slice | What is machine-checked | What is not covered |
|---|---|---|
| [UU 12/2011, Pasal 7–8](https://peraturan.bpk.go.id/Details/39188/uu-no-12-tahun-2011) | Seven levels, UU/Perppu at the same level, strict ordering, and the Article 8(2) recognition criterion | Article 8(1) issuers, validity of particular acts, repeal, judicial review, and conflict resolution |
| [UU PPh, Pasal 17, HPP version](https://www.pajak.go.id/sites/default/files/2021-12/Salinan%20UU%20Nomor%207%20Tahun%202021.pdf#page=56) | Domestic-individual marginal rates on PKP, rounding, monotonicity, and examples at every threshold | Gross-to-PKP calculation, PTKP, credits, withholding, exceptions, final tax, and other taxpayer classes |
| [UU 7/2021, commencement](https://stats.pajak.go.id/id/siaran-pers/presiden-ri-sahkan-uu-harmonisasi-peraturan-perpajakan) | The year-aware example recognizes tax year 2022; unsupported years do not return a result | Later-year consolidation or determination that the schedule ceased in 2023 |

`hppTax ⟨250_000_000⟩` means “run this historical rate schedule on Rp250 million of **already determined taxable income**.” It does not mean Rp250 million of salary, revenue, or cash due. `forYear 2023 ... = none` means “not in this catalog,” not “no tax” or “the law expired.”

## Lean batches

The [batch ledger](docs/lean-batches.md) tracks what can run, what remains out of scope, and which sources support it. The historical PPh Pasal 17 batch has a reproducible trace:

```sh
lake exe pph17 2022 60001000
lake exe kup3 entity verified 2
```

The PPh trace shows the bracket math; the KUP trace shows the filing period and any independently verified extension, not a calendar due date. Both cite the exact clauses and report missing inputs.

## National instrument inventory

The [national inventory](docs/national-inventory.md) lists **9,834 distinct official catalog links** across UU, Perppu, PP, and Perpres. A separate pinned discovery index points to 6,978 as-enacted instrument entries and their section files. These sources overlap; do not add the counts. Neither is a current-law consolidation or a count of executable Lean rules. The [LawCodex index](docs/lawcodex-index.md) adds offline Pasal lookup across 9,797 as-enacted documents, with repeated headings and explanatory material kept separate.

```sh
python3 scripts/national_index.py --find UU 7 2021
```

## Tax corpus pilot

[The original UU HPP PDF](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah)
is pinned by SHA-256. The curated [amendment index](corpus/tax/hpp-2021-amendments.json)
covers all **19 KUP** and **11 PPh** numbered instructions in HPP Pasal 2–3,
with a PDF page and target articles or chapter for each. The generator turns
those rows into typed Lean records; Lean checks the enumerations. This is
coverage of an amendment list, not the full underlying statutes, their
cross-references, or a current consolidation.

The KUP pilot models the baseline annual filing periods in Pasal 3(3)(b–c)
and the extension cap in Pasal 3(4). A qualifying notice is an explicit
assumption, not something the model decides. It produces elapsed months,
not a filing date, and does not assess modern implementing rules or relief.
The next coverage milestone is to reconcile later texts and rulings before
creating a consolidated snapshot.

## Run

With [Elan](https://github.com/leanprover/elan) and Python 3 installed:

```sh
bash scripts/check.sh
```

`lake build` builds the library and checks `HukumIDTests.lean`. GitHub Actions only run by manual dispatch. No mathlib dependency. See [coverage plan](docs/coverage.md) and [provision registry](corpus/provisions.json).

## Reference-linter pilot

`lake exe lawlint` checks an actual reference in the original UU 12/2011:
Pasal 8 ayat (1) points to Pasal 7 ayat (1). The original fixture resolves;
a synthetic draft deleting the target fails. Both results are checked by Lean.
Unindexed targets and duplicate targets are reported separately. This does
not flag a real drafting fault or claim an inventory of all references.

## Project methodology

[Compilation guidelines](docs/compiling-law.md) apply [Bommarito’s framework](https://michaelbommarito.com/blog/compiling-the-law/): source provenance, structural links, typed meaning, executable rules, and human judgment are distinct. A passed Lean build is evidence about an encoded model, not proof of legal fidelity. Coverage and review are reported separately.

[Lexifina’s Indonesian corpus](https://github.com/lexifina/indonesia-law) is a discovery candidate for the source and linking layers, not the project’s semantic standard or a substitute for promulgated texts. Pin and cross-check any imported material before using it.
