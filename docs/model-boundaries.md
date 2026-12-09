# Reusing the annual balance boundaries

| Boundary | Current implementation | What to reuse |
| --- | --- | --- |
| Source and edition | [Source.lean](../HukumID/Source.lean), [PPhAnnualBalanceSources.lean](../HukumID/Tax/PPhAnnualBalanceSources.lean), [annual balance evidence](pph-annual-balance.md) | Use `Citation` and keep the legal effective period distinct from the supported case period. Where multiple versions are modeled, `resolveAt` preserves gaps and overlaps. |
| Typed facts | [PPhAnnualBalanceFacts.lean](../HukumID/Tax/PPhAnnualBalanceFacts.lean) | Use domain-specific inputs and explicit evidence states. Zero is an amount, while missing and unverified are evidence states. |
| Executable rule | [PPhAnnualBalanceRule.lean](../HukumID/Tax/PPhAnnualBalanceRule.lean), [PPh17.lean](../HukumID/Tax/PPh17.lean) | Keep arithmetic deterministic. Put theorems next to the functions they describe. |
| Case composition | [PPhAnnualBalance.lean](../HukumID/Tax/PPhAnnualBalance.lean), [PPh17Trace.lean](../HukumID/Tax/PPh17Trace.lean) | Check case scope before applying facts. Carry the applied inputs, result, year, and source citations into the trace. |
| CLI | [PPhAnnualBalanceMain.lean](../app/PPhAnnualBalanceMain.lean) | Parse input, invoke the case, and render the trace or typed abstention. Keep published CLI contracts stable. |

## Sequence for the next slices

1. **KUP calendar and extension.** Start from the [Pasal 3 relative-period
   model](../HukumID/Tax/KUP3.lean). Pin the historical calendar, extension
   notification, and any day-shift provisions for a chosen case. Add typed
   year-end dates and verified notice facts, with an abstention when the
   relevant calendar or notice evidence is missing. Keep month arithmetic
   pure and compose it with the existing relative-period result. Check month
   ends and leap days, notice timing immediately before, at, and after the
   applicable boundary, and the two-month cap. Exercise the dated case through
   a CLI without changing the relative-period command.
2. **Legislation and version conflicts.** Extend the existing
   [KUP 43A overlay fixture](../HukumID/Tax/KUP43AHistory.lean) with sourced
   commencement or transition boundaries before adding broader conflict
   rules. Use synthetic gap and overlap examples to show when a selector
   abstains, alongside a dated before-and-after official example. Keep
   [hierarchy](../HukumID/Legislation/Hierarchy.lean) and
   [reference integrity](../HukumID/Legislation/ReferenceLint.lean) as structural
   checks. Require explicit authority and a scoped rule for resolving a
   conflict, including any special rule or court overlay.
3. **Further taxes.** Add one bounded case at a time, starting with an
   ordinary PPN transaction with a supplied tax base and one evidenced rate
   schedule. Define its own base, period and regime types, prove its arithmetic,
   and test an official example plus a rate or scope boundary through its
   entry point. Reuse citations, version resolution, and the trace pattern.
   Keep PPN and PPh credit eligibility in their respective tax modules.

Extract shared code when two implemented cases establish the same contract.
