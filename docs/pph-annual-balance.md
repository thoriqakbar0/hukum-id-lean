# 2022 PPh annual balance

The case covers an ordinary, full-year domestic individual in Indonesia for tax
year 2022. Supply already-determined PKP and a caller-verified total of eligible
Pasal 28(1) credits in whole rupiah. The credit total needs its own tax year.
Zero is a valid verified total. Missing evidence, unverified evidence, and a
different credit year each produce a distinct abstention.

```sh
lake exe pphbalance 2022 74575000 verified 2022 2148000
```

Using this command asserts the taxpayer scope. The `verified` argument records
the caller's attestation. Omit credit arguments for missing evidence or pass
`unverified` if verification is pending. Exit codes are 0 for a balance, 1 for
an abstention, and 2 for malformed arguments.

## Governing text and source comparison

The sources below concern national law in Indonesia. The software accepts only
tax year 2022. That boundary is a coverage decision.

| Applied clause | Governing edition for this slice | Operation |
| --- | --- | --- |
| UU PPh Pasal 17(1)(a) and (4) | [UU 7/2021 Pasal 3 angka 7](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=55), applicable from tax year 2022 under [UU HPP Pasal 17(1)](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=103) | Round PKP down to whole thousands and apply the ordinary marginal schedule through the existing trace. |
| UU PPh Pasal 28(1) | [UU 10/1994 Pasal I angka 31](https://peraturan.go.id/files/uu10-1994.pdf#page=49) | Compare the scheduled tax after applying eligible credits for the same tax year. Eligibility and aggregation are supplied facts. |
| UU PPh Pasal 28A | [UU 10/1994 Pasal I angka 32](https://peraturan.go.id/files/uu10-1994.pdf#page=50) | If scheduled tax is strictly below credits, report the excess amount. Examination, offsets against tax debts and sanctions, and any refund determination are outside the model. |
| UU PPh Pasal 29 | [UU 36/2008 Pasal I angka 22](https://jdih.kemenkeu.go.id/api/download/FullText/2008/36TAHUN2008UU.htm), effective 1 January 2009 under Pasal III | If scheduled tax is strictly above credits, report the shortfall amount. Payment and filing dates are outside the model. |

Exact balance is equality under the Pasal 28(1) subtraction. The trace cites
both strict comparisons for this branch, since neither applies at equality.
The scope, PKP, and credit eligibility are inputs. Independent legal review
of the executable interpretation has not been recorded.

The [original UU 7/1983](https://jdih.kemenkeu.go.id/api/download/fullText/1983/7TAHUN~1983UU.htm)
contained Pasal 28 and 29. The [first amendment, UU 7/1991](https://jdih.kemenkeu.go.id/api/download/fulltext/1991/7TAHUN~1991UU.HTM),
left both in place. UU 10/1994 replaced Pasal 28 (angka 31), inserted
Pasal 28A (angka 32), and replaced Pasal 29 (angka 33), effective 1 January
1995 under Pasal III. [UU 17/2000 Pasal I](https://jdih.kemenkeu.go.id/api/download/fulltext/2000/17TAHUN2000UU.htm)
left these three clauses in place. UU 36/2008 replaced Pasal 29 and carried
forward Pasal 28 and 28A. [UU 11/2020 Pasal 111](https://pajak.go.id/en/node/63094)
changed PPh Pasal 2, 4 and 26. UU HPP Pasal 3 replaced the Pasal 17 schedule
and left the three balance clauses in place. [Perppu 2/2022 Pasal 111](https://jdih.kemenkeu.go.id/api/download/a7aa487f-b8db-4c43-952a-9fc751750ff4/PERPU_2_TAHUN_2022.pdf#page=623),
promulgated on 30 December 2022, changed PPh Pasal 2 and 26 and left all four
applied articles in place.

The Ministry of Finance's [2023 SDSN Pajak](https://jdih.kemenkeu.go.id/api/download/50e4f976-7d46-4bbc-9230-e213a1674197/SDSN%20Pajak.pdf#page=247),
PDF pp. 247–249, is an editorial consolidation through UU 6/2023, which
enacts Perppu 2/2022. It locates the clauses and provides a cross-check. The
trace cites the amendment instruments for the governing wording. The
[1994 JDIH HTML transcription](https://jdih.kemenkeu.go.id/api/download/fulltext/1994/10TAHUN~1994UUHAL3.HTM)
shows Pasal 25(5) in Pasal 28(1)(f). The Ditjen PP enactment PDF and SDSN
both show Pasal 26(5). The model consumes only the attested aggregate and
does not implement the individual credit categories.

Source bytes checked on 2026-12-09:

| Copy | SHA-256 |
| --- | --- |
| SDSN Pajak PDF | `45716e25368d0218b53857841a22decd123897902e6fe24b71a25b17f4336dfc` |
| UU 10/1994 Ditjen PP PDF | `031dd54daec2648569a538c60a3d83ddcb7291d0631d0bdc3964dc5b48293bfe` |
| Perppu 2/2022 JDIH PDF | `c859bf31083ff2f62304ecbc078fdeeba97d42fad1b466007447e87237f0521e` |
| UU 10/1994 JDIH HTML, part 3 | `c3da6001b875bec51025b591a6ae8ec0daf0b902bb7f2e0158746b06d9c496dd` |
| UU 36/2008 JDIH HTML | `77aef905cb880210457ba4fcb800532b3f40df1ecfd78a3f8fc4f3f9158d48aa` |
| UU HPP DJP PDF | `ab3b2823922cd98556b93e84a201f42c551d726e27531150767b28e1b64a9e64` |

## Verification

DJP's [Konsultan, Contoh 1](https://pajak.go.id/index.php/en/node/37829) provides
independent expected figures for 2022. PKP of Rp74,575,000 produces scheduled
tax of Rp5,186,250. With Rp2,148,000 of eligible credits, the shortfall is
Rp3,038,250. The fixture uses these published amounts without replaying
DJP's PKP or eligibility derivations.

Lean checks the three classifications for every pair of nonnegative
whole-rupiah amounts. For a shortfall, credits plus the positive difference
equal scheduled tax. For excess credits, scheduled tax plus the positive
difference equals credits. For exact balance, the two inputs are equal.
Case fixtures exercise the public Lean entry point at equality and one
rupiah on both sides, with verified zero and with rejected facts. The
local suite also runs the CLI and checks amounts, citations, and exit codes.
See the [verification skill](../.agents/skills/pph-annual-balance/SKILL.md)
for the scratch mutation.
