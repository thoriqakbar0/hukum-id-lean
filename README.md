# Hukum Indonesia Lean

Run historical Indonesian tax calculations locally in Lean 4. Trace each
result to the articles of law it uses.

## What does it mean to verify a law?

In [*what it would mean to compile the law*](https://michaelbommarito.com/blog/compiling-the-law/),
Michael Bommarito explains the difference between linking to a statute and
writing code that applies it.

Take Pasal 29. When does a taxpayer still owe income tax after credits?
For the 2022 consultant example, I separate three questions.

1. **Which text applies?** Trace Pasal 29 of Indonesia's Income Tax Law
   through its [amendment history](docs/pph-annual-balance.md) to check
   which wording the model uses for 2022.
2. **What happens in this case?** The [model](HukumID/Tax/PPhAnnualBalance.lean)
   calculates the consultant's tax, applies the eligible credits and reports
   a shortfall under Pasal 29.
3. **Does the code follow that rule in every case it covers?** Lean checks
   [a proof](HukumID/Tax/PPhAnnualBalanceRule.lean) that the model reports a
   shortfall if and only if the tax exceeds the eligible credits.

That proof would still hold if I entered the wrong tax rate. A reviewer
must compare the [rates in the model](HukumID/Tax/PPh17.lean) with the
statute and check whether the rule applies to the taxpayer.

No lawyer has independently reviewed these models. Don't use them to file a
tax return.

## Check a 2022 income tax calculation

Treating missing tax credits as zero would overstate the balance by
**Rp2,148,000** in the Indonesian tax office's
[consultant example](docs/pph-annual-balance.md#verification).

Install [Elan](https://github.com/leanprover/elan), then clone the repository.

```sh
git clone https://github.com/thoriqakbar0/hukum-id-lean.git
cd hukum-id-lean
```

Elan downloads the [pinned Lean version](lean-toolchain) on first use.

**On macOS 27**, use Apple's Clang before the first build to avoid a
`__DATA_CONST` startup error. If you already hit this error, run `lake clean` to
remove the old build first.

```sh
# macOS 27 only
export LEAN_CC=/usr/bin/clang
export LIBRARY_PATH="$(lean --print-prefix)/lib${LIBRARY_PATH:+:$LIBRARY_PATH}"
```

Use Rp74,575,000 in taxable income (*Penghasilan Kena Pajak*) and Rp2,148,000 in
credits. Both belong to 2022. The `verified` argument means you checked the
credits yourself.

```sh
lake exe pphbalance 2022 74575000 verified 2022 2148000
```

Look for these three lines just before the source links.

```text
Modeled schedule total: Rp5186250
Attested eligible credits for 2022: Rp2148000
Shortfall (Pasal 29): Rp3038250
```

The model applies 5% to the first Rp60 million and 15% to the remaining
Rp14,575,000. Subtracting the credits leaves **Rp3,038,250**.

### What happens if you leave out the credits?

Run the same example without the last three arguments.

```sh
lake exe pphbalance 2022 74575000
```

The command exits with status 1 and prints
`Unknown: missing eligible credit evidence.` It gives no balance.

With an explicit zero, the command reports a shortfall of Rp5,186,250.

```sh
lake exe pphbalance 2022 74575000 verified 2022 0
```

Change only the credit year to 2021. The command reports the mismatch and exits
with status 1.

```sh
lake exe pphbalance 2022 74575000 verified 2021 2148000
```

### What Lean proves

For any two nonnegative amounts in whole rupiah,
[`classify_conserves`](HukumID/Tax/PPhAnnualBalanceRule.lean) proves that the
balance accounts for every rupiah.

| If the model reports | Lean checks |
| --- | --- |
| A shortfall | Credits plus the shortfall equal the tax. |
| Excess credits | Tax plus the excess equals the credits. |
| An exact balance | Tax and credits are equal. |

The [annual balance model](HukumID/Tax/PPhAnnualBalance.lean) assumes an
ordinary domestic individual for the full 2022 tax year. You supply taxable
income and eligible credits. The [case notes](docs/pph-annual-balance.md)
explain why credit eligibility and refund decisions fall outside the model.

I found
[two different references in Pasal 28(1)(f)](docs/pph-annual-balance.md#governing-text-and-source-comparison).
The ministry's HTML points to Pasal 25(5). The enacted PDF points to Pasal
26(5). Either way, the calculation above gives the same answer because I
supplied the credit total.

## Other calculations you can run

Run these examples from the repository root. Each command prints the sources it
used.

| Command | What to check |
| --- | --- |
| `lake exe pph17 2022 60001000` | Only Rp1,000 falls in the 15% bracket. The [income tax model](HukumID/Tax/PPh17.lean) and its [calculation trace](HukumID/Tax/PPh17Trace.lean) agree on Rp3,000,150. |
| `lake exe kup3 entity verified 2` | The [filing period model](HukumID/Tax/KUP3.lean) adds two months to the [four-month period](docs/coverage.md#kup-pasal-3-coverage-scorecard) for an entity. |
| `lake exe kup3date 2022-12-31 verified 2023-04-30 2023-05-15` | The [2022 entity example](docs/kup-calendar.md) uses the date in the verified notice, 15 May 2023. |
| `lake exe ppn 2010-04 ordinary 25000000` | The [April 2010 example](docs/lean-batches.md#batch-6-output-ppn-on-one-domestic-sale-of-goods) gives Rp2,500,000 in [value-added tax](HukumID/Tax/PPN.lean) on a Rp25 million sale. |

For the
[May and June 2010 example](docs/lean-batches.md#batch-7-monthly-ppn-balances),
May's Rp2,500,000 credit covers June's Rp1,000,000 shortfall. The
[monthly model](HukumID/Tax/PPNBalance.lean) carries Rp1,500,000 into July.

```sh
lake exe ppnbalance ordinary 2010-05 2000000 verified 4500000 \
  next 2010-06 3000000 verified 2000000
```

You can also test the limits. Both commands exit with status 1. The first asks
for a year outside the model. The second supplies an unverified extension
notice.

```sh
lake exe pph17 2023 0
lake exe kup3 entity unverified
```

## Find a provision

You can look up many more articles than you can run. With Python 3, search the
local indexes for UU 7/2021 and the places where Pasal 43A appears.

```sh
python3 scripts/national_index.py --find UU 7 2021
python3 scripts/lawcodex_index.py --find UU 7 2021 --pasal 43A
```

The second command finds two candidates, one in the body and one in the appendix
or explanation.

The [national inventory](docs/national-inventory.md) records 9,834 distinct
Ditjen PP catalog URLs. The Lexifina and [LawCodex](docs/lawcodex-index.md)
indexes overlap with that inventory. A match tells you where to look. You still
need to check the edition and effective date.

For example, the [KUP Pasal 43A timeline](HukumID/Tax/KUP43AHistory.lean)
records the day of promulgation but lacks the time. Ask which version applied at
a particular minute on 29 October 2021 and the model returns an unknown result.
If several versions match, [`resolveAt`](HukumID/Source.lean) reports the
ambiguity.

## Verify the repository

Run the local checks with Bash, Python 3 and the pinned Lean toolchain.

```sh
bash scripts/check.sh
```

The script builds the Lean proofs, checks the
[provision registry](corpus/provisions.json) and tests the commands against
saved examples. It also checks expected failures. Exit status 0 means all these
checks passed.

For a narrower check, run `lake exe lawlint` to inspect
[cross-references](HukumID/Legislation/ReferenceLint.lean) in the
[statutory hierarchy](HukumID/Legislation/Hierarchy.lean). The
[HPP amendment index](HukumID/Tax/HPPIndex.lean) links 30 amendment instructions
to their PDF pages.

## Sources and scope

The [compilation criteria](docs/compiling-law.md) adapt Michael Bommarito's
five levels to Indonesian law.
Use these guides to check a model against its sources.

- The [coverage plan](docs/coverage.md) explains how to count provisions. The
  [model boundaries](docs/model-boundaries.md) list the assumptions behind each
  calculation.
- The [proof and example ledger](docs/lean-batches.md) records the sources,
  checks and exclusions for each model.
- The [OCR guide](docs/ocr.md) explains how to transcribe a scanned page
  locally. The standard checks need no OCR software.
- The [Legalese L4 example](l4/README.md) implements the annual balance
  separately and has its own comparison test.

See the [contribution guide](CONTRIBUTING.md) and [license](LICENSE).
