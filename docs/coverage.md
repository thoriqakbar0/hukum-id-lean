# From statute to checked model

## Corpus definition

Before reporting a percentage, freeze a dated inventory and publish its denominator. Inventory tracks national law and regional law separately. Case law and binding decisions are linked evidence with their own versioning, not treated as a statutory rank. Customary law and disputed doctrines require explicit provenance and review and cannot be marked complete just because a national inventory was processed.

Suggested order:

1. **Source graph and public law:** UUD 1945 and amendments; UU/Perppu, PP, Perpres and Article 8 regulations; promulgation, commencement, transition, amendment and repeal; MK/MA review decisions and applicable territorial scope.
2. **National taxes:** PPh taxpayer classes, PKP/PTKP, final regimes and withholding, KUP procedure and deadlines, PPN/PPnBM, stamp duty, PBB, customs and excise; audit, objection, appeal, and treaty exceptions as separately scoped modules.
3. **Regional taxes and regional law:** HKPD, implementing instruments and local rate/eligibility provisions, separately by province and kabupaten/kota. No national default when local source data is missing.
4. **Other substantive and procedural law:** civil/commercial, criminal/procedure, administrative, labor, family, land, consumer and other sectoral regimes. Add cross-references rather than copying overlapping rules.

Use JDIH BPK and official promulgated documents for national inventory, Ministry of Finance JDIH and DJP for tax, official MK / MA and local JDIH for judgments and regional sources. For each retrieved version save identifiers, official locator, retrieval timestamp and checksum; preserve the original wording separately from interpretations. Check amendments, repeals, transition clauses and binding rulings before scheduling a version as applicable. The current registry is curated seed data, not an inventory of the entire corpus.

## KUP Pasal 3 coverage scorecard

As of 9 December 2026, the `kup3` command executes part of **3 of 20 citation
leaves** in the Indonesian national KUP Pasal 3. This score uses the wording
enacted by UU 28/2007, Pasal I angka 4, and the model at commit `8d350c5`.
The date records when coverage was measured. The source PDF has SHA-256
`2cca78d98d67a5449819ee4720de3eb1148530f0ef0717062aa88b5aed3a732f`.
[Official enactment, PDF pp. 10–12](https://www.peraturan.go.id/files/uu28-2007.pdf#page=10)

| Measure | Leaves | What counts |
| --- | ---: | --- |
| Source located and indexed here | 20/20 | A leaf appears in the page inventory below. |
| Typed inputs and operators | 3/20 | The model represents the taxpayer class, baseline months, and extension months used by these leaves. |
| Scoped executable behavior | 3/20 | A supported case exercises the leaf through `kup3`. |
| Complete executable behavior | 0/20 | The model determines the full filing deadline and applicable conditions for the leaf. Calendar dates and notice qualification remain outside its scope. |
| Recorded independent legal review | 0/20 | A reviewer has independently assessed the translation for that leaf and the project has recorded the result. |

The measures overlap. For example, (4) contributes to the indexed, typed, and
scoped counts. The denominator counts each of the 15 ayat once, replacing (3)
with its three letters and (7) with its four letters (15 − 2 + 3 + 4 = 20).
Page references use the start of the provision text rather than the
continuation cue at the foot of the preceding page.

| PDF page | Citation leaves | Behavior in this edition's model |
| --- | --- | --- |
| 10 | (1), (1a), (1b) | Indexed only |
| 11 | (2), (3)(a) | Indexed only |
| 11 | (3)(b) | Individual annual return, three months after year-end |
| 11 | (3)(c) | Entity annual return, four months after year-end |
| 11 | (3a), (3b), (3c) | Indexed only |
| 11 | (4) | Up to two extra months for an externally verified notice |
| 11 | (5) | Indexed only. The caller supplies notice verification. |
| 12 | (5a), (6), (7)(a), (7)(b), (7)(c), (7)(d), (7a), (8) | Indexed only |

To replay the distinction between (4) and (5), run `lake exe kup3 entity verified 2`
to obtain six months after year-end. With `lake exe kup3 entity unverified`,
the model abstains. Neither call checks the documents required by (5).
[Lean model](../HukumID/Tax/KUP3.lean) · [Batch evidence](lean-batches.md#batch-2-historical-kup-annual-spt-filing-period)

The [2022 entity calendar case](kup-calendar.md) adds dated behavior for two already-counted leaves, (3)(c) and (4). The scorecard above preserves the earlier model snapshot.

## Acceptance for each clause

- Identify instrument, article/paragraph/letter, official source, jurisdiction, date or tax year, and amendment links. Separate legal validity windows from which years software has checked.
- State inputs, exceptions and the interpretation in plain Indonesian or English. Model unknown facts and unsupported scope explicitly. Overlapping versions produce ambiguity; code does not break ties by order.
- Compile a Lean declaration, verify normal, boundary and negative examples, and prove key properties. Keep disputed readings as distinct models. Do not use `sorry`, new axioms, or unchecked shortcuts to make a proof pass.
- Record independent legal review separately from mathematical verification. `partial` and `scoped` entries must disclose exclusions. Build success cannot promote an entry to legally reviewed.

Pasal 7 ranking does not by itself settle conflicts, special versus general rules, or whether a rule was validly made. PPh formulas do not infer filing obligations, taxpayer status, or current rates from a historical schedule.
