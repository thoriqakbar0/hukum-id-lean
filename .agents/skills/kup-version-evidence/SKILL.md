---
name: kup-version-evidence
description: Formally verify KUP point-in-time source selection in Hukum ID Lean when changing dated evidence windows, statutory versions, or court overlays. Do not use it to determine real-case legal applicability.
---

# KUP version evidence

Use Lean because the risk is a silent fallback in a function already written in Lean, and the proof should cover arbitrary inventories, not just the test dates.

**Property:** a successful selection at or after the recorded ruling minute, inside the fixture and with a valid WIB timestamp, requires exactly one matching record with the court source and the court-conditioned edition. Missing, overlapping, or mismatched evidence must not get an unconditioned result. Returning the old text could hide a material court condition.

On 29 October 2021 the HPP promulgation date is known only to the day. For any inventory and valid minute that day, `select_indeterminate_on_promulgation_day` requires `.indeterminateCommencementTime`. To exercise this proof in a scratch copy, make the lower day bound strict and rebuild. The proof must fail at midnight.

- Implementation and proof: [KUP43AHistory.lean](../../../HukumID/Tax/KUP43AHistory.lean), declarations `select`, `select_requires_court_source`, and `asOf`. `select` delegates uniqueness to `resolveAt` in [Source.lean](../../../HukumID/Source.lean).
- Evidence and bounds: [batch 3](../../../docs/lean-batches.md). Compare the original source to the court's operative order. The minute key orders a deliberately bounded snapshot; it does not decide when the law binds a real case.
- Checks: [HukumIDTests.lean](../../../test/HukumIDTests.lean), `KUP43AHistoryTests`. Run `lake build HukumIDTests` for a fast proof check and `bash scripts/check.sh` before landing. No hosted CI.

## Make the check fail once

In a scratch copy, remove the source-identity disjunct from `select` while leaving the edition check. Run `lake build HukumIDTests`. Lean must reject `select_requires_court_source`: a record with the right edition label but the wrong source can now pass. The dedicated wrong-source example is an additional check. Restore the original and rerun the local suite. Do not weaken the theorem to get green.

If the proof fails on an intended change, check whether the resolver contract or the evidence/scoping assumptions changed. Show the smallest dated example (records, input and selected source), and update the implementation and proof together if the design really changed. A passing proof does not validate document completeness, legal meaning, or any filing outcome.

## Coverage sync

Baseline resolver commit: `482620760358979a3912f1b1660db839032c5db1`. The model and test blob IDs below identify the verified source for the predecessor, HPP commencement day, and court overlay. Rerun the local suite and both scratch mutations when the covered source changes.

Model blob: `3c953fd071aa03d92d2e00af38f9cc194022d356`
Test blob: `3306513426b636e8bef33fee99e654f0f363b614`
