# Hukum ID Lean

Find Indonesian laws and run a few historical rules in Lean 4. The index is
broad. The rules we can execute are deliberately narrow.

## What works today

- **Find a law.** The [national inventory](docs/national-inventory.md) has
  9,834 official catalog links. The separate [LawCodex index](docs/lawcodex-index.md)
  has 181,000 candidate Pasal labels across 9,797 documents. These sources
  overlap. Neither tells you what law is in force today.
- **Run a rule and see its source.** The [batch ledger](docs/lean-batches.md)
  shows how the historical PPh Pasal 17 schedule calculates tax on
  already-determined taxable income (PKP), and how KUP Pasal 3 calculates a
  filing period in months. Neither command tells you what to file or pay.
- **Check a citation or track a change.** Lean checks one real reference in
  UU 12/2011 and flags it when we remove its target in a test. The KUP Pasal
  43A fixture keeps the original HPP text separate from the later court ruling
  and refuses to choose when evidence is missing or conflicts.

The [registry](corpus/provisions.json) tracks **7 scoped provision groups**.
We’ve also indexed [30 HPP amendment instructions](corpus/tax/hpp-2021-amendments.json).
An index entry isn’t a formalized rule. No independent legal review is recorded.

## Try it

Install [Elan](https://github.com/leanprover/elan) and Python 3, then run from the
repository root:

```sh
python3 scripts/lawcodex_index.py --find UU 7 2021 --pasal 43A
lake exe pph17 2022 60001000
lake exe kup3 entity verified 2
bash scripts/check.sh
```

The first command finds source links. The second shows how Rp60,001,000 of PKP
yields Rp3,000,150 under the modeled 2022 schedule. The third shows a four-month
baseline plus a two-month extension **if you’ve already verified the notice**.
The last command runs the offline checks. GitHub Actions is manual-only.

## What Lean checks

[Lean Canadian Law](https://github.com/richardsondx/lean-canadian-law#how-the-checking-works)
is a useful model for checking structure at scale. It keeps each section’s
context with its number so a section and a schedule can both have a “1” without
being confused. Its [corrections](https://github.com/richardsondx/lean-canadian-law/blob/main/CORRECTIONS.md)
also show why that matters: the original import counted some quoted provisions
as if they belonged to the law quoting them. We face the same risk when an
Indonesian amending act prints another law’s Pasal inside its own text.

We follow [Bommarito’s distinction](https://michaelbommarito.com/blog/compiling-the-law/):
**finding a provision, checking its links, and running its rule are different
jobs.** Lean checks the data and rules we give it. A passing build does not prove
we imported the right text or interpreted it correctly. See the
[compilation guidelines](docs/compiling-law.md) for what counts as an executable
batch and how we report coverage.
