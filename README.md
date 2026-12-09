# Hukum ID Lean

Lean 4 models of selected Indonesian tax rules and legislative structure.
Each model is tied to the provisions it encodes.

## Tax rules

- **PPh Pasal 17 · 2022 individual income tax.** Calculates the marginal
  rates on already-determined taxable income (PKP), rounded down to the
  nearest Rp1,000. Lean proves that increasing PKP cannot lower the modeled
  tax. [Model](HukumID/Tax/PPh17.lean) · [Calculation trace](HukumID/Tax/PPh17Trace.lean)
- **KUP Pasal 3 · Annual return filing periods.** Models the historical
  three-month period for individuals, four months for entities, and up to
  two extra months for a verified extension notice. The result is expressed
  in months after the tax year ends. [Model](HukumID/Tax/KUP3.lean)

## Legislative structure

- **UU 12/2011, Pasal 7–8.** Encodes the hierarchy of regulations listed in
  Pasal 7 and the recognition criterion in Pasal 8(2).
  [Model](HukumID/Legislation/Hierarchy.lean)
- **UU 12/2011, Pasal 8(1) → Pasal 7(1).** Checks that this citation resolves
  and that deleting the target makes the check fail.
  [Reference check](HukumID/Legislation/ReferenceLint.lean)
- **UU HPP, Pasal 2–3.** Records and checks the numbered amendment lists:
  19 instructions for KUP and 11 for PPh. [Lean index](HukumID/Tax/HPPIndex.lean)
- **KUP Pasal 43A · Source history.** Keeps the HPP text and the later
  Constitutional Court ruling as separate records. Lean proves that a
  successful lookup after the recorded ruling, within the modeled period,
  requires a unique matching record that cites the ruling.
  [Model](HukumID/Tax/KUP43AHistory.lean)

## Run it

With [Elan](https://github.com/leanprover/elan) and Python 3 installed:

```sh
lake exe pph17 2022 60001000   # Rp3,000,150 under the modeled schedule
lake exe kup3 entity verified 2  # 4 months + 2 months
lake exe lawlint
bash scripts/check.sh
```

[Sources and checks for each batch](docs/lean-batches.md)
