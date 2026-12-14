import HukumID.Tax.PPNSharedAdjustment

open HukumID.Tax.PPNSharedAdjustment
open HukumID.Tax.PPN (Period)

private def parseScope : String → Option Scope
  | "verified-truck" => some .verifiedTruck
  | "unverified" => some .unverified
  | "other" => some .outside
  | _ => none

private def parse (args : List String) : Option (Period × Scope × Option Facts) := do
  match args with
  | [month, scope] => return (← Period.parse? month, ← parseScope scope, none)
  | [month, scope, inputTax, original, qualifying, total] =>
    return (← Period.parse? month, ← parseScope scope,
      some ⟨← inputTax.toNat?, ← original.toNat?, ⟨← qualifying.toNat?, ← total.toNat?⟩⟩)
  | _ => none

private def message : Unknown → String
  | .unsupportedPeriod => "unsupportedPeriod: only the 2011 books adjustment in 2012 is modeled"
  | .outsideFirstThreeMonths => "outsideFirstThreeMonths: adjustment period must be January–March 2012 for these books"
  | .unverifiedScope => "unverifiedScope: truck, original credit, or actual turnover not verified"
  | .unsupportedScope => "unsupportedScope: only the attested 2011 truck case is modeled"
  | .missingFacts => "missingFacts: supply input tax, originally credited input tax and actual qualifying and total turnover"
  | .initialCreditExceedsInput => "initialCreditExceedsInput: prior credit exceeds original input tax"
  | .zeroActualTotal => "zeroActualTotal: actual total must be positive"
  | .qualifyingExceedsTotal => "qualifyingExceedsTotal: actual qualifying turnover exceeds the total"
  | .fractionalRupiah => "fractionalRupiah: a modeled annual amount is not exact; no rounding"
  | .noVersion => "noVersion: no matching PMK evidence"
  | .overlappingVersions => "overlappingVersions: matching PMK evidence is ambiguous"
  | .wrongEdition => "wrongEdition: not the pinned PMK source"

def main (args : List String) : IO UInt32 := do
  let some (month, scope, evidence) := parse args
    | IO.eprintln "Usage: lake exe ppnsharedadjust YYYY-MM verified-truck|unverified|other [INPUT_PPN ORIGINALLY_CREDITED ACTUAL_QUALIFYING_TURNOVER ACTUAL_TOTAL_TURNOVER]"
      return 2
  match explain month scope evidence with
  | .ok trace =>
    IO.println s!"Previously credited annual portion: Rp{trace.priorAnnual.rupiah}"
    IO.println s!"Recalculated annual input PPN: Rp{trace.actualAnnual.rupiah}"
    IO.println s!"Add credit: Rp{addCredit trace}"
    IO.println s!"Reduce credit: Rp{reduceCredit trace}"
    IO.println "2011 financial-year adjustment only. Does not compute a net return or filing date."
    for citation in trace.sourceClauses do
      IO.println s!"{citation.instrument}, {citation.provision}: {citation.officialUrl}"
    return 0
  | .error reason =>
    IO.eprintln s!"Unknown: {message reason}."
    return 1
