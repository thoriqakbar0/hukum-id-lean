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

A point-in-time lookup for Indonesia's KUP Pasal 43A returns the source text and dating evidence for the requested WIB minute. The inventory covers 28 October 2021 through 13 February 2024 inclusive.

| Lookup in WIB | Evidence returned |
| --- | --- |
| 28 October 2021 | UU 28/2007 as the source of the predecessor wording. Pasal I angka 57 inserted Pasal 43A and Pasal II angka 3 set commencement on 1 January 2008. The lookup begins on the day before HPP promulgation. [UU 28/2007, pp. 57 and 59](https://www.peraturan.go.id/files/uu28-2007.pdf#page=57) |
| Any minute on 29 October 2021 | Indeterminate. HPP Pasal 19 ties commencement to promulgation. The promulgation block gives the date alone. [UU 7/2021, pp. 103–104](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=103) |
| 30 October 2021 to 13 February 2024 at 14:53 | HPP wording. Pasal 2 angka 13 inserted ayat (1a), changed ayat (2), and changed the explanation of ayat (1). [UU 7/2021, p. 28](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=28) |
| 13 February 2024, 14:54 through 23:59 | HPP wording plus the court's conditions on ayat (1) and (4). The recorded minute comes from the close of public pronouncement. [Putusan MK 83/PUU-XXI/2023, orders 2–3](https://s.mkri.id/public/content/persidangan/putusan/putusan_mkri_9609_1707811688.pdf#page=257) · [Closing block, p. 276](https://s.mkri.id/public/content/persidangan/putusan/putusan_mkri_9609_1707811688.pdf#page=276) |

**Predecessor check.** Perppu 5/2008, enacted by UU 16/2009, amended KUP Pasal 37A(1). The later Cipta Kerja amendment list in UU 11/2020 Pasal 113 ends with Pasal 44B and leaves Pasal 43A untouched. This supports the choice of the 2007 wording on 28 October 2021. [UU 16/2009 and attachment, pp. 7–8](https://jdih.kemenkeu.go.id/api/download/206ada4f-269c-4488-bcad-07d26af80ec4/16TAHUN2009UU.pdf#page=7) · [UU 11/2020, pp. 647–668](https://jdih.kemenkeu.go.id/api/download/71e4c64f-45fa-44a4-a5fb-23879fb098b5/11TAHUN2020UU.pdf#page=647)

**Source pins.** SHA-256 of the official PDFs checked for the 9 December 2026 snapshot:

| Instrument | SHA-256 |
| --- | --- |
| UU 28/2007 | `2cca78d98d67a5449819ee4720de3eb1148530f0ef0717062aa88b5aed3a732f` |
| UU 16/2009 with attachment | `0c134357a15e9e9b475909cefa54458c69b086a52310847965e65b0ade3dfac3` |
| UU 11/2020 | `0313995bbe2295d284841256afac37b68f76811b5c94467960027cf43e77a1d8` |

The [HPP manifest](../corpus/tax/hpp-2021-amendments.json) pins the promulgated text. The MK PDF digest is `2821b1c07b3d244aea900a273f6caff219febe1bd185318bd0eba0062bb4f485`.

**Replay.** Import `HukumID.Tax.KUP43AHistory` and run `#eval HukumID.Tax.KUP43AHistory.asOf ⟨2021, 10, 29, 12, 0⟩`. Change the day to 28 or 30 to inspect the source on either side. Where the timing is established, selection requires one matching record with the expected edition and source. Missing or overlapping records produce distinct errors. The fixture leaves retroactivity, implementing regulations, and the characterization of an actual official act to case-specific analysis. Independent legal review is outstanding.

## Batch 4: historical individual PPh annual balance

- **Executable scope:** 2022 ordinary full-year domestic individual, with
  supplied PKP and a verified, same-tax-year eligible credit total.
- **Provenance and evidence:** The [annual balance notes](pph-annual-balance.md)
  pin the rate, credit, and comparison clauses and replay DJP's shortfall
  example. Lean proves classification and conservation on whole rupiah.
- **Review:** independent legal review has not been recorded. The model covers
  the arithmetic balance and leaves PKP, eligibility, payment and filing dates,
  and refund decisions outside its scope.

## Batch 5: historical KUP entity filing date

For a full calendar year ending 31 December 2022, `kup3date` computes the
ordinary filing date and tests an attested first extension notice against the
published cutoff and the two-month cap. An omitted or unverified notice leaves
the deadline unresolved. The [case and evidence](kup-calendar.md) give the
commands, source digests, amendment history, and limits of the interpretation.

## Batch 6: output PPN on one domestic sale of goods

Run `lake exe ppn 2010-04 ordinary 25000000` to replay example (a) in the
statutory explanation of Pasal 8A(1). PKP A sells taxable goods for cash at
a VAT-exclusive selling price of Rp25,000,000. At 10%, the seller's output
PPN is **Rp2,500,000**. The printed example supplies the amounts. April 2010
is the model's chosen tax period. [Penjelasan, PDF p. 48](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=48)

| Input or rule | Governing provision in UU 8/1983 as amended by UU 42/2009 |
| --- | --- |
| Tax point | The caller supplies the month in which the sale took place. This case assumes delivery and payment coincided. Pasal 11 addresses delivery and advance payments. [PDF pp. 18–19](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=18) |
| Regime | `ordinary` attests to a taxable supply of goods by a PKP in Indonesia's customs area, charged on the selling price without a special facility. Pasal 4(1)(a) covers the domestic supply. [PDF p. 9](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=9) |
| Tax base | Supply the already-determined Harga Jual in whole rupiah. Pasal 1 angka 17–18 defines DPP and Harga Jual. The seller's price excludes PPN and invoice discounts. [PDF p. 5](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=5) |
| Output tax | Pasal 7(1) states the ordinary 10% rate. Pasal 8A(1) multiplies the applicable rate by the DPP. [Rate, PDF p. 12](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=12) · [Formula, PDF p. 13](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=13) |

**Period and provenance.** Indonesia promulgated UU 42/2009 on 15 October
2009. Pasal II gave it effect on 1 April 2010. The model covers only that
first month. The Ministry of Finance records subsequent amendments in its
instrument history. The official 2009 PDF checked on 9 December 2026 has
SHA-256 `a8d57e4828e7f59f1a69d7fd45e40d821b9c9610dee809ea7a6dbef7fa53e071`.
[Commencement and promulgation, PDF pp. 24–25](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=24) · [JDIH amendment history](https://jdih.kemenkeu.go.id/dok/uu-8-tahun-1983/files)

**Arithmetic boundary.** A base of Rp10 produces exactly Rp1 of output PPN.
Bases of Rp9 and Rp11 produce a fractional rupiah, so the model abstains.
Zero is a supplied amount. An omitted base is a missing fact. The calculation
ends at output tax for one sale. Input credits, net remittance, invoice rounding,
PPnBM, exemptions, exports and alternative tax bases are outside the slice.
Independent legal review is outstanding.
