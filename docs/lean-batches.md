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

## Batch 7: monthly PPN balances

The [Lean model](../HukumID/Tax/PPNBalance.lean) replays the example in
[Penjelasan Pasal 9(4), PDF pp. 50–51](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=50).
Both inputs are tax amounts in whole rupiah. Supply the output first, then the
verified creditable input for the same month.

```sh
lake exe ppnbalance ordinary 2010-05 2000000 verified 4500000 next 2010-06 3000000 verified 2000000
```

| 2010 period | Output PPN | Creditable input | Opening carry | Remit | Carry to next month |
| --- | ---: | ---: | ---: | ---: | ---: |
| May | 2,000,000 | 4,500,000 | 0 | 0 | 2,500,000 |
| June | 3,000,000 | 2,000,000 | 2,500,000 | 0 | 1,500,000 |

June's output exceeds its own input by Rp1,000,000. The May credit covers that
amount. The remaining Rp1,500,000 goes to July. July is outside the evaluation
window. A standalone June run assumes no initial carry and yields Rp1,000,000
to remit. An exact offset leaves both amounts zero. The proof
`two_months_conserve` checks that the intermediate credit cancels once across
the two periods. Removing the carry in a scratch copy breaks the proof.

For [Pasal 9(5), PDF pp. 52–53](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=53),
`mixed` supplies three verified input amounts in order of attribution to
taxable, non-taxable, and exempt supplies. The printed example gives
Rp2,500,000 of output and Rp1,500,000 of creditable input. The example leaves
the month unspecified. We use May and compute Rp1,000,000 to remit.
The separate [Pasal 9(6) example](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=54)
has shared costs. The model abstains there.

```sh
lake exe ppnbalance ordinary 2010-05 2500000 mixed 1500000 300000 500000
lake exe ppnbalance ordinary 2010-05 3500000 shared  # Unknown, exit 1
```

**Scope.** The caller attests that one Indonesian PKP has no initial credit
balance and neither month is a fiscal year-end or closure. The caller verifies
the books, invoices, credit eligibility and the absence of a special regime or
refund exception. Missing or unverified inputs, an unsupported period, or
nonconsecutive rows leave the run unresolved. The model excludes later
invoices under Pasal 9(9), refunds, filing, assessments and payment deadlines.
It does not infer monthly totals from the April single-sale model.

**Edition and checks.** UU 42/2009 Pasal I angka 11 amended UU 8/1983.
The [source record](../corpus/tax/ppn-2009.json) pins the Ministry of Finance
PDF, retrieval time, commencement and pages for [local extraction](ocr.md).
[Pasal 9(2)](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=13)
pairs the period's input and output,
[paragraphs (3) and (4)](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=14)
govern the differences, and
[paragraph (5)](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=15)
limits directly attributable input. Pasal II sets 1 April 2010 as commencement.
The [JDIH history](https://jdih.kemenkeu.go.id/dok/uu-8-tahun-1983/files)
places the later 2020 and 2021 amendments outside these months.

| Additional cross-check | Retrieved UTC | SHA-256 |
| --- | --- | --- |
| [PMK 72/PMK.03/2010, Pasal 2 and 12](https://jdih.kemenkeu.go.id/api/download/fulltext/2010/72~PMK.03~2010Per.htm) covers carry and refund exceptions from 1 April 2010. | 2026-12-12 00:33:43 | `a505fba0d7f9e00020071d4ecd3646d0f571485cff531358fd149d8a13c1c5ab` |
| [PMK 78/PMK.03/2010, Pasal 2–3 and 10](https://jdih.kemenkeu.go.id/api/download/fulltext/2010/78~PMK.03~2010Per.htm) addresses uncertain attribution from 1 April 2010. Its allocation method is excluded. | 2026-12-12 00:33:46 | `1cc46a0fd6212f7014848f48d8eb17b34602f13d1364c9cc9ba67aab9fc853d7` |
| [MK summary, 68/PUU-XVII/2019, p. 1](https://s.mkri.id/public/content/persidangan/sinopsis/sinopsis_perkara_695_Ikhtisar%2068PUU2019.pdf#page=1) records rejection of a challenge including Pasal 9(2) on 26 February 2020. The model makes no retroactive registration determination. | 2026-12-12 00:34:24 | `4253e1aa755a67b9f090da73261381a810010180fa253172cb0eb61b1a1aa686` |

**Coverage on 12 December 2026.** Of the four selected paragraphs (2), (3),
(4) and (5), four are sourced, indexed, typed and executable within this
scope. Zero have independent legal review. This count covers only these
paragraphs. Other provisions cited for context and exclusions do not count.

## Batch 8: later-period PPN input credits

[Pasal 9(9), PDF p. 18](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=18)
allows an eligible, not-yet-credited input to be taken in a later tax period
within three months of the original period's end, subject to the accounting
and audit conditions. The [explanation, PDF pp. 58–59](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=58)
illustrates an invoice dated 7 July 2010. The example permits crediting in
July or through October. This model covers only the later-period route:
August through October, not July. November is outside that route, not a
finding that the credit is lost. The explanation addresses correcting the
original SPT separately; this model does not evaluate that option.

```sh
lake exe ppnlate 2010-07 2010-10 yes yes yes      # supported
lake exe ppnlate 2010-07 2010-11 yes yes yes      # outside later-period window
lake exe ppnlate 2010-07 2010-10 yes yes unknown  # audit status not established
```

The last three arguments attest respectively that this is an ordinary,
otherwise eligible input that has not already been credited; that the input
tax was neither expensed nor capitalized; and that no audit has been
conducted. `no` means the stated condition is not met; `unknown` means it
has not been verified. Both stop the route, with different explanations.

**Scope and provenance.** Both supplied periods must fall in April–December
2010. This is a software boundary, not the law's sunset. [Pasal II, PDF p. 24](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=24)
starts the edition on 1 April 2010; the [JDIH history](https://jdih.kemenkeu.go.id/dok/uu-8-tahun-1983/files)
lists subsequent statutory amendments after the fixture. The [existing PDF pin](../corpus/tax/ppn-2009.json)
matched the downloaded bytes. The model does not infer the origin period from
an invoice, decide if a credit is eligible, compute its amount, update a
monthly balance, prevent duplicate claims across calls, decide when an audit
legally begins, or evaluate current law.

**Verification.** A successful trace carries Lean proofs that the claimed
month is strictly later and no more than three months after the original one,
and that all three prerequisite attestations are confirmed. Local tests
exercise October versus November, same and earlier periods, unknown versus
contradicted evidence, and missing, overlapping, and wrong sources. This is one
additional partial provision record, not an independently reviewed legal rule.

## Batch 9: provisional shared PPN input

[UU PPN Pasal 9(6), PDF p. 16](https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page=16)
delegates the allocation of shared input tax when the taxable share cannot
be determined directly. [PMK 78/PMK.03/2010, Pasal 2–3 and Lampiran II](https://jdih.kemenkeu.go.id/api/download/fulltext/2010/78~PMK.03~2010Per.htm)
gives the initial calculation. Examples 1 and 3 each use Rp20,000,000 of
input tax and a 70% estimate, giving a provisional Rp14,000,000 in February
and April 2011 respectively.

```sh
lake exe ppnshared 2011-02 verified-shared 20000000 70 100
lake exe ppnshared 2011-04 verified-shared 20000000 7 10
lake exe ppnshared 2011-02 verified-shared 1 1 2  # fractional rupiah: unknown
```

**Inputs.** The caller attests to a PKP and otherwise eligible input related
to mixed supplies that cannot be directly attributed, outside the special
schemes excluded by PMK Pasal 7. Supply comparable estimated weights for
qualifying and total supplies, not realized sales and not an inferred ratio
from output VAT. The model does not choose the forecast basis. Lean proves
that every successful credit equals the intended ratio exactly and does not
exceed the supplied input. Zero total, a qualifying share above the total,
missing facts, or a fraction of one rupiah stop the calculation.

**Provenance and limits.** Only the two example months are supported. PMK
Pasal 10 states 1 April 2010 commencement; the instrument was promulgated on
5 April 2010 (BN 168). The official HTML bytes retrieved for this batch
matched SHA-256 `1cc46a0fd6212f7014848f48d8eb17b34602f13d1364c9cc9ba67aab9fc853d7`.
Its annex heading contains an apparent instrument-number transcription
artifact; the instrument index, main heading, Pasal 8 annex reference and
worked figures are used together. The [JDIH history](https://jdih.kemenkeu.go.id/dok/78-pmk-03-2010/overview)
and [replacement instrument](https://jdih.kemenkeu.go.id/dok/186-pmk-03-2022)
separate this original rule from later editions. A `ppnshared` result is
not a final credit or an input to `ppnbalance` by default. Annual
recalculation, invoice eligibility and current law are outside this command.
Independent legal review has not been recorded.

## Batch 10: annual PPN adjustment for one shared truck

[PMK 78/PMK.03/2010, Pasal 4(2)(a), Pasal 5 and Lampiran II Contoh 3](https://jdih.kemenkeu.go.id/api/download/fulltext/2010/78~PMK.03~2010Per.htm)
describe revisiting a truck's provisional input credit using actual figures
for the financial year. In the April 2011 example, Rp20,000,000 of input tax
had a Rp14,000,000 provisional credit. With 60% qualifying realized turnover,
the regulation's four-year life gives Rp3,000,000 for one year, against
Rp3,500,000 originally credited for that year. The example reduces input
credit by Rp500,000 in March 2012.

```sh
lake exe ppnsharedadjust 2012-03 verified-truck 20000000 14000000 60000000000 100000000000
lake exe ppnsharedadjust 2012-04 verified-truck 20000000 14000000 60 100  # outside the modeled period
```

**Scope.** The attestation covers a qualifying four-year truck acquired in
2011 and still in the modeled adjustment life, ordinary PKP, calendar-year
books, and the verified amounts for that same truck and year. Supply the
original input tax, the credit **actually taken**, and actual qualifying and
total turnover. Do not substitute the forecast from `ppnshared` for the
verified original claim. Pasal 5's first three months are January–March 2012
for these books, not the due date for submitting any return. Pasal 6's ended
life and Pasal 7's special-scheme cases are outside the slice. It does not
handle other financial years, later amendments or a replacement
edition, multiple assets, the one-year-or-less regime, real-case
classification, or a net return. Partial rupiah calculations abstain.

**Checks.** Lean proves the recomputed amount exactly follows the
four-year ratio, the signed change conserves the credit difference, and
each change direction occurs only on the matching side of equality.
The March result is source-derived; increase and zero-delta fixtures are
synthetic controls within the same modeled year. The HTML source digest
is the one recorded in Batch 9. Independent legal review remains outstanding.
