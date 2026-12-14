import HukumID.Tax.PPN

namespace HukumID.Tax.PPNSharedInput

open PPN (Period)

inductive Scope where
  | verifiedShared
  | unverified
  | outside
  deriving DecidableEq, Repr

/-- Comparable forecast weights, not observed sales or a pre-rounded percentage. -/
structure Forecast where
  qualifying : Nat
  total : Nat
  deriving DecidableEq, Repr

inductive Unknown where
  | unsupportedPeriod
  | unverifiedScope
  | unsupportedScope
  | missingFacts
  | zeroForecastTotal
  | qualifyingExceedsTotal
  | fractionalRupiah
  | noVersion
  | overlappingVersions
  | wrongEdition
  deriving DecidableEq, Repr

def period : Period := ⟨2011, ⟨2, by decide⟩⟩
def april : Period := ⟨2011, ⟨4, by decide⟩⟩

def pmk (provision : String) : Citation :=
  ⟨"PMK 78/PMK.03/2010", provision,
    "https://jdih.kemenkeu.go.id/api/download/fulltext/2010/78~PMK.03~2010Per.htm"⟩

def formulaSource : Citation := pmk "Pasal 3"
def knownVersion : Version Unit :=
  ⟨formulaSource, ⟨period.key, some (april.key + 1)⟩, ()⟩

/-- A provisional allocation is exact and cannot exceed the supplied input tax. -/
structure Allocation (inputTax : Nat) (forecast : Forecast) where
  rupiah : Nat
  positiveTotal : 0 < forecast.total
  validShare : forecast.qualifying ≤ forecast.total
  exact : forecast.total * rupiah = inputTax * forecast.qualifying
  bounded : rupiah ≤ inputTax
  deriving Repr

def calculate (inputTax : Nat) (forecast : Forecast) :
    Except Unknown (Allocation inputTax forecast) :=
  if positive : 0 < forecast.total then
    if valid : forecast.qualifying ≤ forecast.total then
      let scaled := inputTax * forecast.qualifying
      if whole : scaled % forecast.total = 0 then
        let q := scaled / forecast.total
        have eq : forecast.total * q = inputTax * forecast.qualifying := by
          simpa [q, scaled, whole] using (Nat.mod_add_div scaled forecast.total)
        have bound : q ≤ inputTax := by
          apply Nat.le_of_mul_le_mul_left _ positive
          rw [eq, Nat.mul_comm forecast.total inputTax]
          exact Nat.mul_le_mul_left inputTax valid
        .ok ⟨q, positive, valid, eq, bound⟩
      else .error .fractionalRupiah
    else .error .qualifyingExceedsTotal
  else .error .zeroForecastTotal

structure Trace where
  inputTax : Nat
  forecast : Forecast
  allocation : Allocation inputTax forecast
  sourceClauses : List Citation

/-- Only the original PMK's initial allocation, not its later annual recalculation. -/
def explainWith (versions : List (Version Unit)) (month : Period) (scope : Scope)
    (inputs : Option (Nat × Forecast)) : Except Unknown Trace := do
  if month != period && month != april then throw .unsupportedPeriod
  match scope with
  | .verifiedShared => pure ()
  | .unverified => throw .unverifiedScope
  | .outside => throw .unsupportedScope
  let some (inputTax, forecast) := inputs | throw .missingFacts
  let source ← match resolveAt versions month.key with
    | .noMatch => throw .noVersion
    | .ambiguous .. => throw .overlappingVersions
    | .one version =>
      if version.source = formulaSource then pure version.source else throw .wrongEdition
  let allocation ← calculate inputTax forecast
  return ⟨inputTax, forecast, allocation,
    [PPN.source "Pasal 9 ayat (6)" 16, pmk "Pasal 2", source,
      pmk "Pasal 4–5 (recalculation outside this model)", pmk "Pasal 7",
      pmk "Pasal 10", pmk (if month = period then "Lampiran II, Contoh 1" else "Lampiran II, Contoh 3")]⟩

def explain (month : Period) (scope : Scope) (inputs : Option (Nat × Forecast)) :
    Except Unknown Trace :=
  explainWith [knownVersion] month scope inputs

theorem allocation_sound (trace : Trace) :
    trace.forecast.total * trace.allocation.rupiah = trace.inputTax * trace.forecast.qualifying ∧
    trace.allocation.rupiah ≤ trace.inputTax :=
  ⟨trace.allocation.exact, trace.allocation.bounded⟩

end HukumID.Tax.PPNSharedInput
