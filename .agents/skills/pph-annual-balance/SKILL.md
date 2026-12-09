---
name: pph-annual-balance
description: Verify classification, rupiah conservation, and credit-year rejection for the historical 2022 PPh annual balance.
---

# PPh annual balance verification

Use Lean 4 at the version in [lean-toolchain](../../../lean-toolchain).
The proofs run on the production classifier. For arbitrary natural-number
tax and credit amounts, equality must yield exact balance, and each strict
inequality must yield the positive difference on the correct side. Adding
that difference to the smaller amount must recover the larger amount.
Using the wrong comparator can report a shortfall at equality. Dropping the
evidence guard can apply credits from an unrelated year.

- [PPhAnnualBalanceRule.lean](../../../HukumID/Tax/PPhAnnualBalanceRule.lean)
  proves `classify_exact_iff`, `classify_shortfall_iff`, `classify_excess_iff`,
  and `classify_conserves`.
- [PPhAnnualBalance.lean](../../../HukumID/Tax/PPhAnnualBalance.lean) applies
  the classifier after a successful Pasal 17 trace and a matching credit year.
  [HukumIDTests.lean](../../../test/HukumIDTests.lean) covers the supported case,
  equality and one rupiah on either side, verified zero, and rejected facts.
- Run `bash scripts/check.sh` from the repo root. It builds the proofs and
  exercises the CLI. For a focused proof check, run `lake build HukumIDTests`.

## Check the verification on a broken copy

1. In a disposable copy of the repository, change
   `if credits < tax then` to `if credits ≤ tax then` in `classify`.
   Run `lake build HukumIDTests`. The classifier proofs must fail.
2. Restore the classifier in the copy. Delete the year guard in
   `PPhAnnualBalance.explain` and run `bash scripts/check.sh`. It must fail
   on the fixture expecting `wrongCreditYear 2022 2021`. A verified zero
   from 2021 would otherwise produce a 2022 result.
3. Discard the copy and rerun the unmodified suite. For an intentional behavior
   change, check the [source evidence](../../../docs/pph-annual-balance.md)
   before updating the implementation, theorem, or fixture.

The proofs concern whole-rupiah arithmetic. The workflow fixtures assume
the stated case scope, supplied PKP, and attested credit eligibility.
The checks do not establish statutory completeness, filing dates, or refund
approval.

## Coverage sync

Baseline commit before the slice: `361c406d3c57f2bbf69daa456c90c6c574ba6191`.
The first verified implementation is recorded by blob ID because it lands
in the same commit as this skill. Update the record after rerunning the
proofs, CLI suite, and relevant mutation against changed behavior.

- Classifier and proofs: `f839a371654c669fa8e0744ddc943d970640127f`
- Case composition: `564309cdcacaf7120d1fe274d7961b88f0cb1c54`
- Lean fixtures: `67cac8bc5ab73c5c6d4b7d3aa029e874e80fd157`
