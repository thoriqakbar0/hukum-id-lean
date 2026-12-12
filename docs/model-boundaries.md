# Reusing the annual balance boundaries

| Boundary | Current implementation | What to reuse |
| --- | --- | --- |
| Source and edition | [Source.lean](../HukumID/Source.lean), [PPhAnnualBalanceSources.lean](../HukumID/Tax/PPhAnnualBalanceSources.lean), [annual balance evidence](pph-annual-balance.md) | Use `Citation` and keep the legal effective period distinct from the supported case period. Where multiple versions are modeled, `resolveAt` preserves gaps and overlaps. |
| Typed facts | [PPhAnnualBalanceFacts.lean](../HukumID/Tax/PPhAnnualBalanceFacts.lean) | Use domain-specific inputs and explicit evidence states. Zero is an amount, while missing and unverified are evidence states. |
| Executable rule | [PPhAnnualBalanceRule.lean](../HukumID/Tax/PPhAnnualBalanceRule.lean), [PPh17.lean](../HukumID/Tax/PPh17.lean) | Keep arithmetic deterministic. Put theorems next to the functions they describe. |
| Case composition | [PPhAnnualBalance.lean](../HukumID/Tax/PPhAnnualBalance.lean), [PPh17Trace.lean](../HukumID/Tax/PPh17Trace.lean) | Check case scope before applying facts. Carry the applied inputs, result, year, and source citations into the trace. |
| CLI | [PPhAnnualBalanceMain.lean](../app/PPhAnnualBalanceMain.lean) | Parse input, invoke the case, and render the trace or typed abstention. Keep published CLI contracts stable. |

The [2022 KUP calendar case](kup-calendar.md) reuses the relative-period
model for entities and adds dated notice evidence and a historical Sunday cutoff.

The [KUP Pasal 43A timeline](lean-batches.md#batch-3-kup-pasal-43a-version-evidence-fixture)
checks statutory succession and a court-conditioned edition. A new conflict rule
needs evidence identifying the competing provisions, the relevant dates, and
the authority that resolves that particular conflict. The selector abstains on
overlapping records. Hierarchy rank alone supplies no tie-breaker.

The [April 2010 PPN transaction](lean-batches.md#batch-6-output-ppn-on-one-domestic-sale-of-goods)
uses its own selling-price base, tax period and regime. Its source-linked
result ends at the seller's output tax for one supply.

The [May–June 2010 PPN balance](lean-batches.md#batch-7-monthly-ppn-balances)
takes monthly tax totals and verified input evidence. It shares the PPN
period type and enactment links with the April sale. Only the excess computed
for May can enter June as a carry in the two-month run.

Extract shared code when two implemented cases establish the same contract.
