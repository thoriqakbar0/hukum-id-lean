import HukumID.Tax.PPNSharedInput

open HukumID.Tax.PPNSharedInput
open HukumID.Tax.PPN (Period)

private def parseScope : String → Option Scope
  | "verified-shared" => some .verifiedShared
  | "unverified" => some .unverified
  | "other" => some .outside
  | _ => none

private def parse (args : List String) : Option (Period × Scope × Option (Nat × Forecast)) := do
  match args with
  | [month, scope] => return (← Period.parse? month, ← parseScope scope, none)
  | [month, scope, inputTax, qualifying, total] =>
    return (← Period.parse? month, ← parseScope scope,
      some (← inputTax.toNat?, ⟨← qualifying.toNat?, ← total.toNat?⟩))
  | _ => none

private def message : Unknown → String
  | .unsupportedPeriod => "unsupportedPeriod: only the February and April 2011 fixtures are modeled"
  | .unverifiedScope => "unverifiedScope: shared and otherwise eligible input has not been verified"
  | .unsupportedScope => "unsupportedScope: outside the original PMK's shared-cost route"
  | .missingFacts => "missingFacts: give the input tax and both forecast weights"
  | .zeroForecastTotal => "zeroForecastTotal: estimated total must be positive"
  | .qualifyingExceedsTotal => "qualifyingExceedsTotal: qualifying forecast cannot exceed the total"
  | .fractionalRupiah => "fractionalRupiah: no rounding rule is modeled"
  | .noVersion => "noVersion: no matching PMK evidence"
  | .overlappingVersions => "overlappingVersions: matching PMK evidence is ambiguous"
  | .wrongEdition => "wrongEdition: not the pinned PMK source"

def main (args : List String) : IO UInt32 := do
  let some (month, scope, inputs) := parse args
    | IO.eprintln "Usage: lake exe ppnshared YYYY-MM verified-shared|unverified|other [INPUT_PPN QUALIFYING_FORECAST_WEIGHT TOTAL_FORECAST_WEIGHT]"
      return 2
  match explain month scope inputs with
  | .ok trace =>
    IO.println s!"Provisional shared input PPN credit: Rp{trace.allocation.rupiah}"
    IO.println s!"Forecast share: {trace.forecast.qualifying}/{trace.forecast.total}"
    IO.println "Historical initial allocation only. Annual recalculation and real-case eligibility are not evaluated."
    for citation in trace.sourceClauses do
      IO.println s!"{citation.instrument}, {citation.provision}: {citation.officialUrl}"
    return 0
  | .error reason =>
    IO.eprintln s!"Unknown: {message reason}."
    return 1
