import Std

namespace HukumID.Tax.PPhAnnualBalance

inductive Balance where
  | exact
  | shortfall (rupiah : Nat)
  | excess (rupiah : Nat)
  deriving DecidableEq, Repr

def classify (tax credits : Nat) : Balance :=
  if credits < tax then .shortfall (tax - credits)
  else if tax < credits then .excess (credits - tax)
  else .exact

theorem classify_exact_iff (tax credits : Nat) :
    classify tax credits = .exact ↔ tax = credits := by
  by_cases short : credits < tax <;> by_cases excess : tax < credits
    <;> simp [classify, short, excess] <;> omega

theorem classify_shortfall_iff (tax credits amount : Nat) :
    classify tax credits = .shortfall amount ↔ credits < tax ∧ amount = tax - credits := by
  by_cases short : credits < tax <;> by_cases excess : tax < credits
    <;> simp [classify, short, excess] <;> omega

theorem classify_excess_iff (tax credits amount : Nat) :
    classify tax credits = .excess amount ↔ tax < credits ∧ amount = credits - tax := by
  by_cases short : credits < tax <;> by_cases excess : tax < credits
    <;> simp [classify, short, excess] <;> omega

theorem classify_conserves (tax credits : Nat) :
    match classify tax credits with
    | .exact => tax = credits
    | .shortfall amount => amount > 0 ∧ credits + amount = tax
    | .excess amount => amount > 0 ∧ tax + amount = credits := by
  by_cases short : credits < tax <;> by_cases excess : tax < credits
    <;> simp [classify, short, excess] <;> omega

end HukumID.Tax.PPhAnnualBalance
