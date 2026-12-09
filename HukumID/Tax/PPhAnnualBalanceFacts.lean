import HukumID.Tax.PPh17Trace

namespace HukumID.Tax.PPhAnnualBalance

/-- The caller attests that the total is eligible under Pasal 28(1). -/
structure VerifiedCredits where
  taxYear : Nat
  rupiah : Nat
  deriving DecidableEq, Repr

inductive CreditEvidence where
  | missing
  | unverified
  | verified (total : VerifiedCredits)
  deriving DecidableEq, Repr

structure Facts where
  taxYear : Option Nat
  scope : Option PPh17.Scope
  pkp : Option PPh17.PKP
  credits : CreditEvidence
  deriving Repr

inductive Abstention where
  | schedule (reason : PPh17.Unknown)
  | missingCreditEvidence
  | unverifiedCreditEvidence
  | wrongCreditYear (expected supplied : Nat)
  deriving DecidableEq, Repr

end HukumID.Tax.PPhAnnualBalance
