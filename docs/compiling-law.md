# Compiling Indonesian law: acceptance criteria

This project adapts [Michael Bommarito’s five-level framework](https://michaelbommarito.com/blog/compiling-the-law/) to Indonesian law. Build a broad, useful legal index, but reserve **compiled** for a bounded, executable rule. A green Lean build establishes properties of a model; it does not establish that the model is the law.

| Level | What ships | What can be claimed |
|---|---|---|
| L0 — source | Issuer, instrument, promulgated text, exact provision/page, source digest, and a dated record of force or applicability. Preserve later amendments and decisions separately. Label editorial consolidations as such. | Source and edition are traceable. |
| L1 — structure | Stable provision IDs, hierarchy, amendment operations, and cross-reference targets checked against a named snapshot. Mark edges outside the indexed scope separately from broken ones. | Structure or links were checked, not the underlying rule. |
| L2 — typed meaning | Units, exact amounts/rates, strict versus inclusive boundaries, relevant dates, definitions and their scope. Tie operands and references to the actual Indonesian clauses. | Specific operators and terms have been encoded, not necessarily the full provision. |
| L3 — executable model | Typed facts and outcomes, explicit applicable exceptions and precedence, replayable examples, local checks, and a trace showing the version and clauses used. | The stated slice runs and the stated properties hold under its assumptions. |
| L4 — judgment and authority | Record disputed readings, disputed facts, reviewer identity/status where authorized, and how a person can challenge the inputs or interpretation. | No Lean theorem confers legal authority or resolves a disputed fact. |

## Before calling a slice compiled

- **Pin what actually applies.** Identify the instrument, exact clause, governing date or tax period, and which amendments, implementing rules, or rulings were checked. An official but historical edition is not a current-law snapshot.
- **Test the translation, not just the implementation.** Derive expected cases from the original source or an independently checked official example, not the evaluator. Test immediately below, at, and above each relevant boundary; check units, rounding, dates, and exceptions. Deliberately change a comparator, unit, or exception and confirm the suite rejects the wrong result. Keep the Lean proof or replayable counterexample with the rule; no external solver required.
- **Do not guess.** Distinguish at least `unsupportedScope`, `missingFact`, and `unresolvedInterpretation`. An unknown result never silently becomes zero, false, or legally inapplicable. A known result should expose the governing source, rule, period, relevant facts, and any explicit assumptions. Do not hide a judgment in a Boolean without explaining who supplied it.
- **Report review separately.** Track sourced, indexed, typed, executable, and independently legally reviewed coverage against an explicit denominator for that slice. Label machine-checked interpretations without independent review as drafts. Do not count index entries as executable rules or extrapolate a whole-country percentage.

## First end-to-end target

Upgrade the existing historical HPP PPh Pasal 17 schedule on already-determined PKP: attach clause-level evidence, cover every rate/rounding boundary with independently derived fixtures, and return a source trace or an explicit reason the model cannot answer. Keep salary-to-PKP, credits, and filing amount outside that slice. Leave current applicability unclaimed until version reconciliation is verified.

The existing HPP amendment index and reference linter remain structural work; the PPh and KUP pilots already execute scoped rules but do not yet meet this full release checklist. Keep routine verification local with `bash scripts/check.sh`; GitHub Actions remains manual-only.
