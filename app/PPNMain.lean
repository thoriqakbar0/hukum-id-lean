import HukumID.Tax.PPN

open HukumID.Tax.PPN

private def parsePeriod (text : String) : Option Period := do
  let [yearText, monthText] := text.splitOn "-" | none
  guard (yearText.length == 4 && monthText.length == 2)
  let year ← yearText.toNat?
  let month ← monthText.toNat?
  guard (year > 0)
  if valid : 1 ≤ month ∧ month ≤ 12 then some ⟨year, ⟨month, valid⟩⟩ else none

private def parseRegime : String → Option Regime
  | "ordinary" => some .ordinary
  | "other" => some .other
  | _ => none

private def parseBase (text : String) : Option SellingPrice := do
  return ⟨← text.toNat?⟩

private def message : Unknown → String
  | .missingPeriod => "missingPeriod: supply the tax-point month"
  | .unsupportedPeriod => "unsupportedPeriod: only 2010-04 is modeled"
  | .missingRegime => "missingRegime: supply ordinary or other"
  | .unsupportedRegime => "unsupportedRegime: transaction outside the ordinary cash-sale scope"
  | .missingBase => "missingBase: supply VAT-exclusive selling-price DPP in whole rupiah"
  | .noRateVersion => "noRateVersion: no matching rate evidence"
  | .overlappingRateVersions => "overlappingRateVersions: rate evidence is ambiguous"
  | .fractionalRupiah => "fractionalRupiah: exact PPN is not a whole rupiah; no rounding modeled"

private def render (trace : Trace) : IO Unit := do
  let month := trace.period.month.number
  let monthText := if month < 10 then s!"0{month}" else toString month
  IO.println s!"Historical PPN model, tax-point month {trace.period.year}-{monthText}"
  IO.println "Scope: one ordinary domestic cash sale of taxable goods by a PKP in the Indonesian customs area."
  IO.println "Assumptions: supplied tax-point month and VAT-exclusive Harga Jual DPP; no exemption, special base or special regime."
  IO.println s!"Supplied DPP: Rp{trace.suppliedBase.rupiah}"
  IO.println s!"Rate: {trace.rateVersion.value.percent}%"
  IO.println s!"Output PPN: Rp{trace.amount.rupiah}"
  for citation in trace.sourceClauses do
    IO.println s!"{citation.instrument}, {citation.provision}: {citation.officialUrl}"

def main (args : List String) : IO UInt32 := do
  if args.length > 3 then
    IO.eprintln "Usage: lake exe ppn YYYY-MM [ordinary|other] [DPP_IN_WHOLE_RUPIAH]"
    return 2
  let periodArg := args[0]?
  let regimeArg := args[1]?
  let baseArg := args[2]?
  let period := periodArg.bind parsePeriod
  let regime := regimeArg.bind parseRegime
  let base := baseArg.bind parseBase
  if (periodArg.isSome && period.isNone) || (regimeArg.isSome && regime.isNone) ||
      (baseArg.isSome && base.isNone) then
    IO.eprintln "Invalid input: use YYYY-MM, ordinary|other, and an unsigned whole-rupiah DPP without separators."
    return 2
  match explain period regime base with
  | .ok trace =>
    render trace
    return 0
  | .error reason =>
    IO.eprintln s!"Unknown: {message reason}."
    return 1
