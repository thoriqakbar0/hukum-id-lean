import HukumID.Tax.PPNLateCredit

open HukumID.Tax.PPNLateCredit
open HukumID.Tax.PPN (Period)

private def parseAttestation : String → Option Attestation
  | "yes" => some .confirmed
  | "no" => some .contradicted
  | "unknown" => some .unknown
  | _ => none

private def requirement : Requirement → String
  | .ordinaryEligibleUnclaimed => "ordinary, eligible, not already credited input PPN"
  | .notDeductedOrCapitalized => "input PPN not deducted or capitalized"
  | .notAudited => "no audit"

private def message : Unknown → String
  | .unsupportedPeriod => "unsupportedPeriod: both months must be within April–December 2010"
  | .noVersion => "noVersion: no matching rule source"
  | .overlappingVersions => "overlappingVersions: matching rule sources are ambiguous"
  | .wrongEdition => "wrongEdition: not the pinned UU 42/2009 rule source"
  | .notLater => "notLater: only the later-period route is modeled"
  | .beyondLaterWindow => "beyondLaterWindow: later-period cap exceeded; correction of the original SPT is not evaluated"
  | .unverified r => s!"unverified: {requirement r}"
  | .conditionNotMet r => s!"conditionNotMet: {requirement r}"

private def parse (args : List String) : Option (Facts × Evidence) := do
  let [origin, claim, eligible, accounting, audit] := args | none
  return (⟨← Period.parse? origin, ← Period.parse? claim⟩,
          ⟨← parseAttestation eligible, ← parseAttestation accounting, ← parseAttestation audit⟩)

def main (args : List String) : IO UInt32 := do
  let some (facts, evidence) := parse args
    | IO.eprintln "Usage: lake exe ppnlate ORIGIN_YYYY-MM CLAIM_YYYY-MM ELIGIBLE_UNCLAIMED NOT_DEDUCTED_OR_CAPITALIZED NOT_AUDITED (each yes|no|unknown)"
      return 2
  match explain facts evidence with
  | .ok trace =>
    IO.println s!"Later-period route supported: {facts.origin.render} → {facts.claim.render}"
    IO.println "Historical timing only. Assumes the supplied facts are verified; does not determine eligibility or calculate credit."
    for citation in trace.sourceClauses do
      IO.println s!"{citation.instrument}, {citation.provision}: {citation.officialUrl}"
    return 0
  | .error reason =>
    IO.eprintln s!"Unknown: {message reason}."
    return 1
