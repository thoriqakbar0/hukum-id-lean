import HukumID.Tax.PPN

namespace HukumID.Tax.PPNBalance

open PPN (Period)

/-- Ordinary Indonesian PKP, no opening carry, year-end, refund exception or special regime. -/
inductive Scope where
  | ordinary
  | other
  deriving DecidableEq, Repr

structure OutputTax where
  rupiah : Nat
  deriving DecidableEq, Repr

/-- Whole rupiah. For mixed supplies the caller verifies direct attribution from the books. -/
inductive InputTax where
  | eligible (rupiah : Nat)
  | mixed (taxable nonTaxable exempt : Nat)
  deriving DecidableEq, Repr

/-- Pasal 9(5). Purchases for non-taxable and exempt supplies do not enter the credit. -/
def creditable : InputTax → Nat
  | .eligible amount => amount
  | .mixed taxable _ _ => taxable

inductive Evidence where
  | missing
  | unverified
  | shared
  | verified (inputs : InputTax)
  deriving DecidableEq, Repr

/-- Both amounts belong to this one tax period. A prior excess is handled separately. -/
structure Facts where
  period : Period
  output : OutputTax
  inputs : Evidence
  deriving Repr

inductive Unknown where
  | unsupportedScope
  | unsupportedPeriod
  | nonConsecutivePeriods
  | missingInputs
  | unverifiedInputs
  | allocationRequired
  | noVersion
  | overlappingVersions
  | wrongEdition
  deriving DecidableEq, Repr

def may : Period := ⟨2010, ⟨5, by decide⟩⟩
def june : Period := ⟨2010, ⟨6, by decide⟩⟩
def july : Period := ⟨2010, ⟨7, by decide⟩⟩

/-- Only the two months used in the statutory example, not a statutory expiry. -/
def edition : Version (List Citation) :=
  ⟨PPN.source "Pasal I angka 11, Pasal 9 ayat (2)" 13, ⟨may.key, some july.key⟩,
    [PPN.source "Pasal 1 angka 24–25" 6, PPN.source "Pasal 9 ayat (2b), (3), (4), (4a)–(4b)" 14,
     PPN.commencementSource, PPN.source "Penjelasan Pasal 9 ayat (4), May" 50,
     PPN.source "Penjelasan Pasal 9 ayat (4), June" 51]⟩

/-- The dated source and the supporting clauses must belong to the modeled edition. -/
def sources (versions : List (Version (List Citation))) (period : Period) :
    Except Unknown (List Citation) :=
  if !edition.window.contains period.key then .error .unsupportedPeriod
  else match resolveAt versions period.key with
    | .noMatch => .error .noVersion
    | .ambiguous .. => .error .overlappingVersions
    | .one v =>
      if v.source != edition.source || v.value != edition.value then .error .wrongEdition
      else .ok (v.source :: v.value)

structure Trace where
  period : Period
  output : OutputTax
  inputs : InputTax
  opening : Nat
  sourceClauses : List Citation
  deriving Repr

/-- Pasal 9(3). Only the unmatched output tax remains to remit. -/
def remittance (t : Trace) : Nat :=
  t.output.rupiah - (creditable t.inputs + t.opening)

/-- Pasal 9(4). Only the unmatched credit rolls into the next period. -/
def carryForward (t : Trace) : Nat :=
  creditable t.inputs + t.opening - t.output.rupiah

theorem balance_conserves (t : Trace) :
    t.output.rupiah + carryForward t = creditable t.inputs + t.opening + remittance t := by
  unfold carryForward remittance
  omega

theorem balance_thresholds (t : Trace) :
    (0 < remittance t ↔ creditable t.inputs + t.opening < t.output.rupiah) ∧
    (0 < carryForward t ↔ t.output.rupiah < creditable t.inputs + t.opening) := by
  unfold carryForward remittance
  omega

private def month (versions : List (Version (List Citation))) (facts : Facts) (opening : Nat) :
    Except Unknown Trace := do
  let clauses ← sources versions facts.period
  let input ← match facts.inputs with
    | .missing => throw .missingInputs
    | .unverified => throw .unverifiedInputs
    | .shared => throw .allocationRequired
    | .verified input => pure input
  let additional := match input with
    | .eligible _ => []
    | .mixed .. => [PPN.source "Pasal 9 ayat (5)" 15, PPN.source "Penjelasan Pasal 9 ayat (5)" 53]
  return ⟨facts.period, facts.output, input, opening, clauses ++ additional⟩

/-- The only opening credit allowed in June is the computed May excess. -/
def explainWith (versions : List (Version (List Citation))) (scope : Scope) (first : Facts)
    (second : Option Facts) : Except Unknown (List Trace) := do
  if scope != .ordinary then throw .unsupportedScope
  let a ← month versions first 0
  match second with
  | none => return [a]
  | some next =>
    if next.period != a.period.next then throw .nonConsecutivePeriods
    let b ← month versions next (carryForward a)
    return [a, b]

def explain (scope : Scope) (first : Facts) (second : Option Facts := none) :
    Except Unknown (List Trace) :=
  explainWith [edition] scope first second

private theorem month_facts {versions : List (Version (List Citation))} {facts : Facts}
    {opening : Nat} {t : Trace} (h : month versions facts opening = .ok t) :
    t.period = facts.period ∧ t.output = facts.output ∧ t.opening = opening ∧
    facts.inputs = .verified t.inputs := by
  cases s : sources versions facts.period <;> cases i : facts.inputs <;>
    simp [month, s, i, Bind.bind, Except.bind, Pure.pure, Except.pure, throw, MonadExceptOf.throw] at h
  subst t
  simp [i]

/-- In a successful two-month run the intermediate credit cancels exactly once. -/
theorem two_months_conserve {versions : List (Version (List Citation))} {scope : Scope}
    {first second : Facts} {a b : Trace}
    (h : explainWith versions scope first (some second) = .ok [a, b]) :
    a.opening = 0 ∧ b.period = a.period.next ∧ b.opening = carryForward a ∧
    first.inputs = .verified a.inputs ∧ second.inputs = .verified b.inputs ∧
    first.output.rupiah + second.output.rupiah + carryForward b =
      creditable a.inputs + creditable b.inputs + remittance a + remittance b := by
  cases scope with
  | other => contradiction
  | ordinary =>
    cases ha : month versions first 0 with
    | error => simp [explainWith, ha, Bind.bind, Except.bind, Pure.pure, Except.pure] at h
    | ok row =>
      by_cases follows : second.period = row.period.next
      · cases hb : month versions second (carryForward row) <;>
          simp [explainWith, ha, hb, follows, Bind.bind, Except.bind, Pure.pure, Except.pure] at h
        rename_i next
        obtain ⟨rfl, rfl⟩ := h
        obtain ⟨_, outA, start, inputsA⟩ := month_facts ha
        obtain ⟨periodB, outB, carry, inputsB⟩ := month_facts hb
        refine ⟨start, periodB.trans follows, carry, inputsA, inputsB, ?_⟩
        rw [← outA, ← outB]
        have firstBalance := balance_conserves row
        have secondBalance := balance_conserves next
        omega
      · simp [explainWith, ha, follows, Bind.bind, Except.bind, Pure.pure, Except.pure] at h

end HukumID.Tax.PPNBalance
