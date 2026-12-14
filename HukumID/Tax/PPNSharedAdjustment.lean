import HukumID.Tax.PPNSharedInput

namespace HukumID.Tax.PPNSharedAdjustment

open PPN (Period)
open PPNSharedInput (pmk)

inductive Scope where
  | verifiedTruck
  | unverified
  | outside
  deriving DecidableEq, Repr

/-- Verified 2011 turnover figures, not the forecast used in the initial allocation. -/
structure ActualTurnover where
  qualifying : Nat
  total : Nat
  deriving DecidableEq, Repr

structure Facts where
  inputTax : Nat
  originallyCredited : Nat
  actual : ActualTurnover
  deriving Repr

inductive Unknown where
  | unsupportedPeriod
  | outsideFirstThreeMonths
  | unverifiedScope
  | unsupportedScope
  | missingFacts
  | initialCreditExceedsInput
  | zeroActualTotal
  | qualifyingExceedsTotal
  | fractionalRupiah
  | noVersion
  | overlappingVersions
  | wrongEdition
  deriving DecidableEq, Repr

structure Quarter (amount : Nat) where
  rupiah : Nat
  exact : 4 * rupiah = amount
  deriving Repr

private def exactQuarter (amount : Nat) : Except Unknown (Quarter amount) :=
  if whole : amount % 4 = 0 then
    .ok ⟨amount / 4, by simpa [whole] using Nat.mod_add_div amount 4⟩
  else .error .fractionalRupiah

structure Trace where
  facts : Facts
  inputQuarter : Quarter facts.inputTax
  priorAnnual : Quarter facts.originallyCredited
  actualAnnual : PPNSharedInput.Allocation inputQuarter.rupiah
    ⟨facts.actual.qualifying, facts.actual.total⟩
  sourceClauses : List Citation

/-- The adjustment increases available input credit only if the actual annual share is greater. -/
def addCredit (t : Trace) : Nat := t.actualAnnual.rupiah - t.priorAnnual.rupiah

/-- The adjustment reduces available input credit only if the actual annual share is smaller. -/
def reduceCredit (t : Trace) : Nat := t.priorAnnual.rupiah - t.actualAnnual.rupiah

theorem adjustment_conserves (t : Trace) :
    t.priorAnnual.rupiah + addCredit t = t.actualAnnual.rupiah + reduceCredit t := by
  unfold addCredit reduceCredit
  omega

theorem adjustment_directions (t : Trace) :
    (0 < addCredit t ↔ t.priorAnnual.rupiah < t.actualAnnual.rupiah) ∧
    (0 < reduceCredit t ↔ t.actualAnnual.rupiah < t.priorAnnual.rupiah) := by
  unfold addCredit reduceCredit
  omega

theorem actual_is_exact (t : Trace) :
    4 * (t.facts.actual.total * t.actualAnnual.rupiah) =
      t.facts.inputTax * t.facts.actual.qualifying := by
  rw [t.actualAnnual.exact, ← Nat.mul_assoc, t.inputQuarter.exact]

def source : Citation := pmk "Pasal 4 ayat (2) huruf a, T angka 2"
def fixtureVersion : Version Unit :=
  ⟨source, ⟨2012 * 12, some (2012 * 12 + 3)⟩, ()⟩

private def mapCalculationError : PPNSharedInput.Unknown → Unknown
  | .zeroForecastTotal => .zeroActualTotal
  | .qualifyingExceedsTotal => .qualifyingExceedsTotal
  | .fractionalRupiah => .fractionalRupiah
  | .unsupportedPeriod => .unsupportedPeriod
  | .unverifiedScope => .unverifiedScope
  | .unsupportedScope => .unsupportedScope
  | .missingFacts => .missingFacts
  | .noVersion => .noVersion
  | .overlappingVersions => .overlappingVersions
  | .wrongEdition => .wrongEdition

/-- One in-service truck in the 2011 calendar financial year, under the original PMK.
Checks an adjustment period, not the calendar date to file the return. -/
def explainWith (versions : List (Version Unit)) (month : Period) (scope : Scope)
    (evidence : Option Facts) : Except Unknown Trace := do
  if month.year != 2012 then throw .unsupportedPeriod
  if 3 < month.month.number then throw .outsideFirstThreeMonths
  match scope with
  | .verifiedTruck => pure ()
  | .unverified => throw .unverifiedScope
  | .outside => throw .unsupportedScope
  let some facts := evidence | throw .missingFacts
  let rule ← match resolveAt versions month.key with
    | .noMatch => throw .noVersion
    | .ambiguous .. => throw .overlappingVersions
    | .one version =>
      if version.source = source then pure version.source else throw .wrongEdition
  if facts.inputTax < facts.originallyCredited then throw .initialCreditExceedsInput
  let input ← exactQuarter facts.inputTax
  let prior ← exactQuarter facts.originallyCredited
  let actual ← (PPNSharedInput.calculate input.rupiah
    ⟨facts.actual.qualifying, facts.actual.total⟩).mapError mapCalculationError
  return ⟨facts, input, prior, actual,
    [rule, pmk "Pasal 5", pmk "Pasal 6–7", pmk "Pasal 10", pmk "Lampiran II, Contoh 3"]⟩

def explain (month : Period) (scope : Scope) (evidence : Option Facts) : Except Unknown Trace :=
  explainWith [fixtureVersion] month scope evidence

end HukumID.Tax.PPNSharedAdjustment
