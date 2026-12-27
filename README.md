# Hukum Indonesia Lean

Run historical Indonesian tax calculations locally in Lean 4. Trace each
result to the articles of law it uses.

## What does it mean to verify a law?

Suppose your income tax for 2022 is Rp5,186,250. When do you still
owe money under Pasal 29 of Indonesia's Income Tax Law?

Keep the tax fixed. [Change the credits by one rupiah](#try-one-rupiah-on-either-side).

| Eligible credits | Result |
| ---: | --- |
| Rp5,186,249 | You owe Rp1 under Pasal 29. |
| Rp5,186,250 | Your credits cover the tax exactly. |
| Rp5,186,251 | You have Rp1 in excess credits under Pasal 28A. |

The middle row caught a mistake I put in the code. I could still
reproduce the tax office's example with that mistake in place.

### How two rules gave the same answer

[Pasal 29](https://jdih.kemenkeu.go.id/api/download/FullText/2008/36TAHUN2008UU.htm)
says *lebih besar daripada*, or *greater than*. In a copy of the rule,
I changed `credits < tax` to `credits ≤ tax`. At equality, the second
version reported **a shortfall of Rp0**. Both versions put the amount
due at zero. They disagreed about whether Pasal 29 applied.

In the [2022 consultant example from Indonesia's tax office (DJP)](https://pajak.go.id/index.php/en/node/37829),
the consultant had Rp2,148,000 in credits against Rp5,186,250 in tax.
Both versions gave DJP's answer of **Rp3,038,250**. The credits fell
short, so the example never tested what happens at equality.

I asked Lean to check whether the model reports a shortfall if and only
if tax exceeds credits. The [proof](HukumID/Tax/PPhAnnualBalanceRule.lean)
covers every pair of nonnegative amounts in whole rupiah. Lean accepted
the proof for `<` and rejected it for `≤`.

In [*what it would mean to compile the law*](https://michaelbommarito.com/blog/compiling-the-law/),
Michael Bommarito separates [five kinds of work](docs/compiling-law.md).
You find the law in force, follow its references, give its terms a precise
meaning, and write a rule you can run. The fifth question is who gets to
decide the facts and what legal weight the answer carries.

I can prove when the code reports a shortfall and still get the law wrong.

### Which text did I use?

For the 2022 tax year, I traced Pasal 29 back to the 2008 amendment.
Pasal 29 refers to Pasal 28(1) for the credits a taxpayer can count.

I found a discrepancy in two copies of Pasal 28(1)(f). The
[Finance Ministry's HTML](https://jdih.kemenkeu.go.id/api/download/fulltext/1994/10TAHUN~1994UUHAL3.HTM)
points to Pasal 25(5). The [published PDF](https://peraturan.go.id/files/uu10-1994.pdf#page=50)
points to Pasal 26(5). Both provisions exist. Checking that every
reference points to an existing provision would miss the error.

You can [compare the two texts](docs/pph-annual-balance.md#governing-text-and-source-comparison)
and [trace the amendments through 2022](docs/pph-annual-balance.md).

### What can the proof miss?

I could put the wrong [tax rate](HukumID/Tax/PPh17.lean) in the model
and that same proof would still hold. The proof starts with the tax
amount. It says nothing about how I got it.

The same limit applies to the credits. The [model](HukumID/Tax/PPhAnnualBalance.lean)
takes a total you supply. It never decides which payments qualify.
That's why the two copies of Pasal 28 can disagree without changing
the answer you get here.

Suppose the consultant gets a bill for the full Rp5,186,250. They ask,
"Where's the Rp2,148,000 my client already withheld?" Showing them the
proof answers nothing. You need the withholding records and a reading of
Pasal 28. Lean has no authority to settle that dispute.

That's why the program [gives no balance](#what-happens-if-you-leave-out-the-credits)
when you leave out the credits. Treating a missing record as zero would
add Rp2,148,000 to the bill.

No lawyer has independently reviewed these models. Don't use them to file a
tax return.

## Check a 2022 income tax calculation

Try the three credit amounts above, then reproduce the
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

### Try one rupiah on either side

Use the same taxable income (*Penghasilan Kena Pajak*) of Rp74,575,000
in each run. The model calculates Rp5,186,250 in tax. Vary only the
credits. The `verified` argument means you checked the credits yourself.

```sh
lake exe pphbalance 2022 74575000 verified 2022 5186249
lake exe pphbalance 2022 74575000 verified 2022 5186250
lake exe pphbalance 2022 74575000 verified 2022 5186251
```

Compare the balance line from each run.

```text
Shortfall (Pasal 29): Rp1
Exact balance: Rp0
Excess credits (Pasal 28A): Rp1
```

### Reproduce DJP's consultant example

Keep the same income. Use the Rp2,148,000 in credits from DJP's example.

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
