import HukumID.Tax.PPhAnnualBalance

open HukumID HukumID.Tax.PPhAnnualBalance

private def message : Abstention → String
  | .schedule .missingTaxYear => "missing tax year"
  | .schedule .unsupportedTaxYear => "tax year outside this model (2022 only)"
  | .schedule .missingScope => "missing taxpayer scope"
  | .schedule .unsupportedScope => "taxpayer or regime outside this model"
  | .schedule .missingPKP => "missing already-determined taxable income (PKP)"
  | .missingCreditEvidence => "missing eligible credit evidence"
  | .unverifiedCreditEvidence => "eligible credit evidence is unverified"
  | .wrongCreditYear expected supplied =>
    s!"credit tax year {supplied} differs from balance tax year {expected}"

private def renderCitation (role : String) (clause : Citation) : IO Unit :=
  IO.println s!"{role}: {clause.instrument}, {clause.provision}: {clause.officialUrl}"

private def render (trace : Trace) : IO Unit := do
  let schedule := trace.schedule
  IO.println s!"Historical annual PPh balance, tax year {schedule.year}"
  IO.println "Scope: ordinary full-year domestic individual."
  IO.println s!"Input PKP: Rp{schedule.suppliedPKP.rupiah}"
  IO.println s!"Rounded PKP: Rp{schedule.roundedPKPRupiah}"
  for row in schedule.tranches do
    IO.println s!"{row.band.ratePercent}%: Rp{row.baseRupiah} -> Rp{row.amountRupiah}"
  IO.println s!"Modeled schedule total: Rp{schedule.totalRupiah}"
  IO.println s!"Attested eligible credits for {trace.credits.taxYear}: Rp{trace.credits.rupiah}"
  match trace.balance with
  | .exact => IO.println "Exact balance: Rp0"
  | .shortfall amount => IO.println s!"Shortfall (Pasal 29): Rp{amount}"
  | .excess amount => IO.println s!"Excess credits (Pasal 28A): Rp{amount}"
  for clause in schedule.sourceClauses do
    renderCitation "Schedule" clause
  renderCitation "Credits" trace.creditClause
  for clause in trace.outcomeSources do
    renderCitation "Outcome comparison" clause

private def parseCredits : List String → Option CreditEvidence
  | [] => some .missing
  | ["unverified"] => some .unverified
  | ["verified", year, rupiah] => do
    let creditYear ← year.toNat?
    let total ← rupiah.toNat?
    return .verified ⟨creditYear, total⟩
  | _ => none

def main (args : List String) : IO UInt32 := do
  let parsed := do
    let year ← args[0]?.bind String.toNat?
    let pkp ← args[1]?.bind String.toNat?
    let credits ← parseCredits (args.drop 2)
    pure ({ taxYear := some year, scope := some .ordinaryDomesticIndividualFullYear,
            pkp := some ⟨pkp⟩, credits := credits } : Facts)
  let some facts := parsed | do
    IO.eprintln "Usage: lake exe pphbalance TAX_YEAR PKP_RUPIAH [unverified | verified CREDIT_YEAR CREDIT_RUPIAH]"
    return 2
  match explain facts with
  | .ok trace =>
    render trace
    return 0
  | .error reason =>
    IO.eprintln s!"Unknown: {message reason}."
    return 1
