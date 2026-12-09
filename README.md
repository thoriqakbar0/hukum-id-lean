# Hukum ID Lean

An article-by-article Lean 4 formalization of Indonesian law, starting with legislation and tax. The goal is a versioned, auditable corpus, not an unreviewed translation or a tax calculator.

**Coverage: 5 provision entries, all partial or scoped.** Nothing here is represented as a complete statute, authoritative interpretation, or filing recommendation. Lean checks what follows from the model; it does not check whether the interpretation, source consolidation, or taxpayer facts are legally correct.

| Initial slice | What is machine-checked | What is not covered |
|---|---|---|
| [UU 12/2011, Pasal 7–8](https://peraturan.bpk.go.id/Details/39188/uu-no-12-tahun-2011) | Seven levels, UU/Perppu at the same level, strict ordering, and the Article 8(2) recognition criterion | Article 8(1) issuers, validity of particular acts, repeal, judicial review, and conflict resolution |
| [UU PPh, Pasal 17, HPP version](https://www.pajak.go.id/sites/default/files/2021-12/Salinan%20UU%20Nomor%207%20Tahun%202021.pdf#page=56) | Domestic-individual marginal rates on PKP, rounding, monotonicity, and examples at every threshold | Gross-to-PKP calculation, PTKP, credits, withholding, exceptions, final tax, and other taxpayer classes |
| [UU 7/2021, commencement](https://stats.pajak.go.id/id/siaran-pers/presiden-ri-sahkan-uu-harmonisasi-peraturan-perpajakan) | The year-aware example recognizes tax year 2022; unsupported years do not return a result | Later-year consolidation or determination that the schedule ceased in 2023 |

`hppTax ⟨250_000_000⟩` means “run this historical rate schedule on Rp250 million of **already determined taxable income**.” It does not mean Rp250 million of salary, revenue, or cash due. `forYear 2023 ... = none` means “not in this catalog,” not “no tax” or “the law expired.”

## Run

With [Elan](https://github.com/leanprover/elan) and Python 3 installed:

```sh
lake build
python3 scripts/check_corpus.py
```

`lake build` builds the library and checks `HukumIDTests.lean`. No mathlib dependency. See [coverage plan](docs/coverage.md) and [provision registry](corpus/provisions.json).

## Reference-linter pilot

`lake exe lawlint` checks an actual reference in the original UU 12/2011:
Pasal 8 ayat (1) points to Pasal 7 ayat (1). The original fixture resolves;
a synthetic draft deleting the target fails. Both results are checked by Lean.
Unindexed targets and duplicate targets are reported separately. This does
not flag a real drafting fault or claim an inventory of all references.

The architecture follows the separation in [Lexifina’s US project](https://github.com/lexifina/lean-us-law):
dated source corpus → provision and reference graph → checked findings →
separately reviewed interpretations. [Lexifina’s Indonesian corpus](https://github.com/lexifina/indonesia-law)
is an ingestion candidate, not authority: its national README describes
most acts as enacted, without consolidated amendments and court decisions.
Pin an upstream commit and verify a tax sample against official sources before
ingesting; do not treat an omitted reference as broken outside a reviewed scope.
