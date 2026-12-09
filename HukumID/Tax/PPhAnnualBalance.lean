import HukumID.Tax.PPhAnnualBalanceFacts
import HukumID.Tax.PPhAnnualBalanceRule
import HukumID.Tax.PPhAnnualBalanceSources

namespace HukumID.Tax.PPhAnnualBalance

structure Trace where
  schedule : PPh17.Trace
  credits : VerifiedCredits
  creditClause : Citation
  balance : Balance
  deriving Repr

def Trace.outcomeSources (trace : Trace) : List Citation :=
  match trace.balance with
  | .exact => [shortfallSource, excessSource]
  | .shortfall _ => [shortfallSource]
  | .excess _ => [excessSource]

def explain (facts : Facts) : Except Abstention Trace := do
  let schedule ← (PPh17.explain facts.taxYear facts.scope facts.pkp).mapError .schedule
  let credits ← match facts.credits with
    | .missing => throw .missingCreditEvidence
    | .unverified => throw .unverifiedCreditEvidence
    | .verified total => pure total
  if credits.taxYear != schedule.year then
    throw (.wrongCreditYear schedule.year credits.taxYear)
  return ⟨schedule, credits, creditSource, classify schedule.totalRupiah credits.rupiah⟩

end HukumID.Tax.PPhAnnualBalance
