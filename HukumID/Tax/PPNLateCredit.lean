import HukumID.Tax.PPN

namespace HukumID.Tax.PPNLateCredit

open PPN (Period)

structure Facts where
  origin : Period
  claim : Period
  deriving Repr

/-- Each prerequisite is attested separately; missing evidence is not a negative fact. -/
inductive Attestation where
  | confirmed
  | contradicted
  | unknown
  deriving DecidableEq, Repr

inductive Requirement where
  | ordinaryEligibleUnclaimed
  | notDeductedOrCapitalized
  | notAudited
  deriving DecidableEq, Repr

structure Evidence where
  ordinaryEligibleUnclaimed : Attestation
  notDeductedOrCapitalized : Attestation
  notAudited : Attestation
  deriving Repr

inductive Unknown where
  | unsupportedPeriod
  | noVersion
  | overlappingVersions
  | wrongEdition
  | notLater
  | beyondLaterWindow
  | unverified (requirement : Requirement)
  | conditionNotMet (requirement : Requirement)
  deriving DecidableEq, Repr

def laterWindow (facts : Facts) : Prop :=
  facts.origin.key < facts.claim.key ∧ facts.claim.key ≤ facts.origin.key + 3

instance (facts : Facts) : Decidable (laterWindow facts) :=
  inferInstanceAs (Decidable (_ ∧ _))

def ruleSource : Citation := PPN.source "Pasal I angka 11, Pasal 9 ayat (9)" 18
def explanationSource : Citation := PPN.source "Penjelasan Pasal 9 ayat (9)" 58
def exampleSource : Citation := PPN.source "Penjelasan Pasal 9 ayat (9), Juli–Oktober 2010" 59

/-- Only April–December 2010 is checked here. The upper bound is not statutory expiry. -/
def fixtureWindow : Window := ⟨2010 * 12 + 3, some (2011 * 12)⟩

def edition : Version Unit := ⟨ruleSource, fixtureWindow, ()⟩

private def checkVersion (versions : List (Version Unit)) (period : Period) : Except Unknown Unit :=
  if !fixtureWindow.contains period.key then .error .unsupportedPeriod
  else match resolveAt versions period.key with
    | .noMatch => .error .noVersion
    | .ambiguous .. => .error .overlappingVersions
    | .one v =>
      if v.source = ruleSource then .ok () else .error .wrongEdition

private def require (requirement : Requirement) (a : Attestation) :
    Except Unknown (PLift (a = .confirmed)) :=
  match a with
  | .confirmed => .ok ⟨rfl⟩
  | .unknown => .error (.unverified requirement)
  | .contradicted => .error (.conditionNotMet requirement)

structure Trace (facts : Facts) (evidence : Evidence) where
  window : laterWindow facts
  eligible : evidence.ordinaryEligibleUnclaimed = .confirmed
  accounting : evidence.notDeductedOrCapitalized = .confirmed
  audit : evidence.notAudited = .confirmed
  sourceClauses : List Citation

/-- Only the later-period route. Rejection does not decide a same-period or corrected return. -/
def explainWith (versions : List (Version Unit)) (facts : Facts) (evidence : Evidence) :
    Except Unknown (Trace facts evidence) := do
  checkVersion versions facts.origin
  checkVersion versions facts.claim
  if h : laterWindow facts then
    let eligible ← require .ordinaryEligibleUnclaimed evidence.ordinaryEligibleUnclaimed
    let accounting ← require .notDeductedOrCapitalized evidence.notDeductedOrCapitalized
    let audit ← require .notAudited evidence.notAudited
    return ⟨h, eligible.down, accounting.down, audit.down,
      [ruleSource, explanationSource, exampleSource, PPN.commencementSource]⟩
  else
    if facts.claim.key ≤ facts.origin.key then throw .notLater
    else throw .beyondLaterWindow

def explain (facts : Facts) (evidence : Evidence) : Except Unknown (Trace facts evidence) :=
  explainWith [edition] facts evidence

/-- Every returned trace has all three attestations and a strictly later month within the cap. -/
theorem explain_sound {facts : Facts} {evidence : Evidence} (trace : Trace facts evidence) :
    facts.origin.key < facts.claim.key ∧ facts.claim.key ≤ facts.origin.key + 3 ∧
    evidence.ordinaryEligibleUnclaimed = .confirmed ∧
    evidence.notDeductedOrCapitalized = .confirmed ∧ evidence.notAudited = .confirmed :=
  ⟨trace.window.1, trace.window.2, trace.eligible, trace.accounting, trace.audit⟩

end HukumID.Tax.PPNLateCredit
