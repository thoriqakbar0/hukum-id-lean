import HukumID.Tax.PPNBalance

open HukumID.Tax.PPNBalance
open HukumID.Tax.PPN (Period)

private def parseMonth (args : List String) : Option Facts := do
  let date :: amount :: rest := args | none
  let period ← Period.parse? date
  let output ← amount.toNat?
  let inputs ← match rest with
    | [] => some Evidence.missing
    | ["unverified"] => some .unverified
    | ["shared"] => some .shared
    | ["verified", total] => do
      pure (Evidence.verified (.eligible (← total.toNat?)))
    | ["mixed", taxable, nonTaxable, exempt] => do
      pure (Evidence.verified (.mixed (← taxable.toNat?) (← nonTaxable.toNat?) (← exempt.toNat?)))
    | _ => none
  return ⟨period, ⟨output⟩, inputs⟩

private def parse (args : List String) : Option (Scope × Facts × Option Facts) := do
  let kind :: rows := args | none
  let scope ← match kind with
    | "ordinary" => some Scope.ordinary
    | "other" => some Scope.other
    | _ => none
  let (first, rest) := rows.span (· != "next")
  let a ← parseMonth first
  match rest with
  | [] => return (scope, a, none)
  | _ :: second => return (scope, a, some (← parseMonth second))

private def message : Unknown → String
  | .unsupportedScope => "outside the ordinary PKP scope"
  | .unsupportedPeriod => "only May and June 2010 are covered"
  | .nonConsecutivePeriods => "the second period must immediately follow the first"
  | .missingInputs => "missing input tax evidence"
  | .unverifiedInputs => "input tax eligibility has not been verified"
  | .allocationRequired => "shared input tax requires the unmodeled Pasal 9(6) allocation"
  | .noVersion => "missing Pasal 9 evidence"
  | .overlappingVersions => "overlapping Pasal 9 evidence"
  | .wrongEdition => "unexpected Pasal 9 edition"

private def render (rows : List Trace) : IO Unit := do
  IO.println "Historical PPN balance for one Indonesian PKP, whole rupiah."
  IO.println "Assumptions: no initial carry, year-end, refund exception or special regime."
  IO.println "The caller verifies same-month totals, invoice validity and credit eligibility."
  for row in rows do
    IO.println s!"Period: {row.period.render}"
    IO.println s!"Output PPN: Rp{row.output.rupiah}"
    if let .mixed taxable nonTaxable exempt := row.inputs then
      IO.println s!"Verified attribution: taxable Rp{taxable}, non-taxable Rp{nonTaxable}, exempt Rp{exempt}"
    IO.println s!"Creditable input PPN: Rp{creditable row.inputs}"
    IO.println s!"Opening carry: Rp{row.opening}"
    IO.println s!"PPN to remit: Rp{remittance row}"
    IO.println s!"Carry to {row.period.next.render}: Rp{carryForward row}"
  for clause in (rows.flatMap Trace.sourceClauses).eraseDups do
    IO.println s!"{clause.instrument}, {clause.provision}: {clause.officialUrl}"

def main (args : List String) : IO UInt32 := do
  let some (scope, first, second) := parse args | do
    IO.eprintln "Usage: lake exe ppnbalance ordinary|other MONTH [next MONTH]"
    IO.eprintln "MONTH = YYYY-MM OUTPUT [verified CREDIT | mixed TAXABLE NON_TAXABLE EXEMPT | shared | unverified]"
    return 2
  match explain scope first second with
  | .ok rows =>
    render rows
    return 0
  | .error reason =>
    IO.eprintln s!"Unknown: {message reason}."
    return 1
