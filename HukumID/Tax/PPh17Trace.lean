import HukumID.Tax.PPh17

namespace HukumID.Tax.PPh17

inductive Scope where
  | ordinaryDomesticIndividualFullYear
  | outsideModel
  deriving DecidableEq, Repr

inductive Unknown where
  | missingTaxYear
  | unsupportedTaxYear
  | missingScope
  | unsupportedScope
  | missingPKP
  deriving DecidableEq, Repr

structure Trace where
  year : Nat
  suppliedPKP : PKP
  roundedPKPRupiah : Nat
  tranches : List Line
  totalRupiah : Nat
  sourceClauses : List Citation
  deriving Repr

/-- One historical HPP schedule, not a current-law service or a filing calculation.
The caller supplies the scope decision and already-determined PKP. -/
def explain (year : Option Nat) (scope : Option Scope) (pkp : Option PKP) :
    Except Unknown Trace := do
  let some y := year | throw .missingTaxYear
  if y != supportedYear then throw .unsupportedTaxYear
  let some s := scope | throw .missingScope
  if s != .ordinaryDomesticIndividualFullYear then throw .unsupportedScope
  let some p := pkp | throw .missingPKP
  let rows := lines p
  return ⟨y, p, rounded p, rows, lineTotal rows, [effectiveSource, roundingSource, ratesSource]⟩

theorem trace_total (p : PKP) :
    (explain (some supportedYear) (some .ordinaryDomesticIndividualFullYear) (some p)).toOption.map
        Trace.totalRupiah = some (hppTax p) := rfl

end HukumID.Tax.PPh17
