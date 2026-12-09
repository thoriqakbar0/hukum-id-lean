# Lean batch ledger

One bounded rule family per batch. Use the [compilation checklist](compiling-law.md), test locally, and keep legal review separate from build status. The [instrument inventory](national-inventory.md) is a map for choosing batches, not executable coverage.

## Batch 1: historical individual PPh schedule

- **Executable scope:** full-year 2022 ordinary domestic individual rate schedule on already-determined, nonnegative annual PKP, in whole rupiah. Excludes income-to-PKP, special/final regimes, partial years, taxpayer classification, credit, withholding and amount payable.
- **Provenance:** original UU HPP [rate table](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=56), [rounding provision](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=57), and [commencement](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=103). Archive SHA-256 is recorded in the [HPP manifest](../corpus/tax/hpp-2021-amendments.json). The 2022 endpoint is a software scope restriction, not a determination that the statute expired.
- **Evidence:** Lean checks monotonicity and the rounding bounds, and the trace and evaluator share the same typed bracket arithmetic. Independent fixture expectations use the source table and rounding clause. CLI checks cover a boundary just into the second bracket, source pages, and unsupported inputs.
- **Try it:** `lake exe pph17 2022 60001000` prints 5% on Rp60,000,000 and 15% on Rp1,000, giving Rp3,000,150 under this model. `lake exe pph17 2022` and `lake exe pph17 2023 0` return different unknowns, not zero.
- **Review:** no independent legal review; not a current-law or filing calculator. No unresolved legal interpretations are evaluated by this narrow endpoint.

## Batch 2: historical KUP annual SPT filing period

- **Executable scope:** elapsed months after year-end for individual or entity annual income-tax returns. The model uses three or four months respectively, plus up to two months only when the user supplies an externally verified notice. No notice claimed, missing notice facts, and a claimed but unverified notice are distinct inputs.
- **Provenance:** [UU 28/2007, Pasal I angka 4](https://www.peraturan.go.id/files/uu28-2007.pdf#page=11), the new KUP Pasal 3(3)(b–c) and (4); PDF SHA-256 `2cca78d98d67a5449819ee4720de3eb1148530f0ef0717062aa88b5aed3a732f`. Paragraph (5)'s supporting requirements and implementing rules are not evaluated.
- **Evidence:** Lean proves the resulting period lies between the baseline and baseline plus two. Cases cover both classes, one and two months, rejection above the cap, and missing or unverified notice. The CLI emits source locations and a period, not a calendar date.
- **Try it:** `lake exe kup3 entity verified 2` traces 4 + 2 = 6 months. `lake exe kup3 entity unverified` abstains rather than assuming no extension.
- **Review:** no independent legal review or current applicability determination. Excludes holidays, relief, deciding whether a return is owed, and deciding whether a notice qualifies.

## Batch 3: KUP Pasal 43A version-evidence fixture

- **Stable citation:** UU 6/1983 (KUP) Pasal 43A. The [historical HPP wording](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=28) and the [court's operative order](https://s.mkri.id/public/content/persidangan/putusan/putusan_mkri_9609_1707811688.pdf#page=257) are separate sources. The court conditions the reading of ayat (1) on the absence of coercive measures and gives a conditioned reading of the delegation in ayat (4), addressing coercive measures and taxpayer rights. Use the exact order for legal interpretation.
- **Evidence dates:** HPP [Pasal 19 and promulgation block](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=103) record 29 October 2021 without a time. The court [closing block](https://s.mkri.id/public/content/persidangan/putusan/putusan_mkri_9609_1707811688.pdf#page=276) records public pronouncement completed on 13 February 2024 at 14:54 WIB, distinct from the deliberation date. The fixture intentionally starts on 30 October 2021, records the court overlay at that minute, and stops at midnight after the pronouncement day. Those bounds limit the software dataset; they do not decide legal applicability, retroactivity, the exact second of effect, or expiry.
- **Source pins:** HPP archive SHA-256 is in the [HPP manifest](../corpus/tax/hpp-2021-amendments.json); MK PDF SHA-256 `2821b1c07b3d244aea900a273f6caff219febe1bd185318bd0eba0062bb4f485`. Original HPP evidence remains attached after the court overlay. This two-source fixture is not a reconstruction from the 2007 text, a complete current consolidation, or a review of implementing regulations.
- **Checks:** Lean evaluates moments before and on the recorded boundary, distinguishes missing and overlapping entries, and rejects an unconditioned HPP entry or a wrong source at the ruling boundary. No predicate decides whether a real act is coercive, violates a right, or is lawful.
- **Try it in Lean:** `#eval HukumID.Tax.KUP43AHistory.asOf ⟨2024, 2, 13, 14, 54⟩` after importing `HukumID.Tax.KUP43AHistory`. Version-evidence coverage only; no added substantive executable provision group or independent legal review.

## Batch 4: historical individual PPh annual balance

- **Executable scope:** 2022 ordinary full-year domestic individual, with
  supplied PKP and a verified, same-tax-year eligible credit total.
- **Provenance and evidence:** The [annual balance notes](pph-annual-balance.md)
  pin the rate, credit, and comparison clauses and replay DJP's shortfall
  example. Lean proves classification and conservation on whole rupiah.
- **Review:** independent legal review has not been recorded. The model covers
  the arithmetic balance and leaves PKP, eligibility, payment and filing dates,
  and refund decisions outside its scope.

## Next batches

1. Add a coverage scorecard for a dated slice, tracking indexed citations, scoped executable behavior, complete executable behavior and independent review separately.
2. Expand deterministic tax and deadline rules, reconciling later sources before making current-applicability claims.
