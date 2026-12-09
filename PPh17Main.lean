import HukumID.Tax.PPh17Trace

open HukumID HukumID.Tax.PPh17

private def message : Unknown → String
  | .missingTaxYear => "missing tax year"
  | .unsupportedTaxYear => "tax year not covered by this model (only 2022)"
  | .missingScope => "missing taxpayer scope"
  | .unsupportedScope => "taxpayer or regime outside this model"
  | .missingPKP => "missing already-determined taxable income (PKP)"

private def render (t : Trace) : IO Unit := do
  IO.println s!"Historical HPP model, tax year {t.year}"
  IO.println "Scope: ordinary full-year domestic individual; not a filing or final tax result."
  IO.println s!"Input PKP: Rp{t.suppliedPKP.rupiah}"
  IO.println s!"Rounded PKP: Rp{t.roundedPKPRupiah}"
  for row in t.tranches do
    IO.println s!"{row.band.ratePercent}%: Rp{row.baseRupiah} -> Rp{row.amountRupiah}"
  IO.println s!"Modeled schedule total: Rp{t.totalRupiah}"
  for c in t.sourceClauses do
    IO.println s!"{c.instrument}, {c.provision}: {c.officialUrl}"

def main (args : List String) : IO UInt32 := do
  if args.length > 2 then
    IO.eprintln "Usage: lake exe pph17 TAX_YEAR [PKP_IN_WHOLE_RUPIAH]"
    return 2
  let yearArg := args[0]?
  let pkpArg := args[1]?
  let year := yearArg.bind String.toNat?
  let pkp := pkpArg.bind String.toNat?
  if (yearArg.isSome && year.isNone) || (pkpArg.isSome && pkp.isNone) then
    IO.eprintln "Invalid input: use unsigned integers without currency symbols or separators."
    return 2
  match explain year (some .ordinaryDomesticIndividualFullYear) (pkp.map PKP.mk) with
  | .ok t =>
    render t
    return 0
  | .error e =>
    IO.eprintln s!"Unknown: {message e}."
    return 1
