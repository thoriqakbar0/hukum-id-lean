# Hukum Indonesia Lean

Find Indonesian laws and run a few historical rules in Lean 4.

## Try it

Install [Elan](https://github.com/leanprover/elan) and Python 3, then run these
commands from the repository root:

```sh
lake exe pph17 2022 60001000
lake exe pphbalance 2022 74575000 verified 2022 2148000
lake exe kup3 entity verified 2
```

- **PPh Pasal 17:** On Rp60,001,000 of taxable income (PKP), the historical
  2022 schedule applies 5% to the first Rp60 million and 15% to the next Rp1,000.
  The result is **Rp3,000,150**, with a breakdown by bracket and links to the
  source. Lean checks that higher PKP cannot lower the modeled tax.
  [Model](HukumID/Tax/PPh17.lean) · [Trace](HukumID/Tax/PPh17Trace.lean)
- **PPh annual balance:** For an ordinary full-year domestic individual in
  2022, the command takes already-determined PKP and an attested same-year
  eligible credit total. This example reports a **Rp3,038,250 shortfall**.
  The trace also supports exact balance and excess credits.
  [Inputs, sources, and proof scope](docs/pph-annual-balance.md)
- **KUP Pasal 3:** The historical annual-filing model starts at three months
  for individuals or four for entities. A verified two-month extension gives
  the entity in this example **six months after year-end**.
  [Model](HukumID/Tax/KUP3.lean)

## Other Lean checks

- **UU 12/2011, Pasal 7–8:** Models the hierarchy of regulations and when
  regulations listed in Pasal 8(1) are recognized. It also checks the citation
  from Pasal 8(1) to Pasal 7(1).
  [Hierarchy](HukumID/Legislation/Hierarchy.lean) · [Citation check](HukumID/Legislation/ReferenceLint.lean)
- **UU HPP, Pasal 2–3:** Checks the numbered lists of amendments: 19 for KUP
  and 11 for PPh. [Lean index](HukumID/Tax/HPPIndex.lean)
- **KUP Pasal 43A:** Tracks the HPP text and the later Constitutional Court
  ruling separately. Lean checks that a successful lookup after the recorded
  ruling returns a unique record that cites it.
  [Source history](HukumID/Tax/KUP43AHistory.lean)

Run `bash scripts/check.sh` for the full local check.
[Sources and verification notes](docs/lean-batches.md) · [License](LICENSE)
