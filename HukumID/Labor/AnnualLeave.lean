import HukumID.Source

namespace HukumID.Labor.AnnualLeave

inductive Scope where
  | ordinaryEmployee
  | unverified
  | other
  deriving DecidableEq, Repr

/-- Completed uninterrupted service months, supplied by a reviewer rather than inferred. -/
inductive Service where
  | verified (months : Nat)
  | unverified
  deriving DecidableEq, Repr

inductive LeaveUse where
  | verifiedTakenUnderRight
  | unverified
  | notAssessed
  deriving DecidableEq, Repr

inductive WageTreatment where
  | fullWage
  | unknown
  | notAssessed
  deriving DecidableEq, Repr

def wageTreatment : LeaveUse → WageTreatment
  | .verifiedTakenUnderRight => .fullWage
  | .unverified => .unknown
  | .notAssessed => .notAssessed

theorem full_wage_requires_verified_use (use : LeaveUse) :
    wageTreatment use = .fullWage ↔ use = .verifiedTakenUnderRight := by
  cases use <;> simp [wageTreatment]

def source (provision : String) (page : Nat) : Citation :=
  ⟨"UU 13/2003 (original enactment)", provision,
    s!"https://peraturan.bpk.go.id/Download/31128/UU%20Nomor%2013%20Tahun%202003.pdf#page={page}"⟩

def floorSource : Citation := source "Pasal 79 ayat (2) huruf c" 32
def implementationSource : Citation := source "Pasal 79 ayat (3)" 32
def wageSource : Citation := source "Pasal 84, insofar as it refers to annual leave" 33

/-- Year 2019 is a checked software fixture before the 2020 amendments, not a legal validity interval. -/
def edition : Version (List Citation) :=
  ⟨floorSource, ⟨2019, some 2020⟩, [implementationSource, wageSource]⟩

inductive Unknown where
  | unsupportedYear
  | unverifiedScope
  | unsupportedScope
  | unverifiedService
  | belowServiceThreshold
  | noVersion
  | overlappingVersions
  | wrongEdition
  deriving DecidableEq, Repr

structure Trace where
  completedMonths : Nat
  meetsThreshold : 12 ≤ completedMonths
  leaveUse : LeaveUse
  sourceClauses : List Citation

def minimumWorkingDays (_ : Trace) : Nat := 12

def explainWith (versions : List (Version (List Citation))) (year : Nat) (scope : Scope)
    (service : Service) (use : LeaveUse) : Except Unknown Trace := do
  if year != 2019 then throw .unsupportedYear
  match scope with
  | .ordinaryEmployee => pure ()
  | .unverified => throw .unverifiedScope
  | .other => throw .unsupportedScope
  let some months := match service with | .verified n => some n | .unverified => none
    | throw .unverifiedService
  let rule ← match resolveAt versions year with
    | .noMatch => throw .noVersion
    | .ambiguous .. => throw .overlappingVersions
    | .one v =>
      if v.source = edition.source && v.value = edition.value then pure v.source else throw .wrongEdition
  if h : 12 ≤ months then
    let sources := [rule, implementationSource] ++
      (if wageTreatment use = .fullWage then [wageSource] else [])
    return ⟨months, h, use, sources⟩
  else throw .belowServiceThreshold

def explain (year : Nat) (scope : Scope) (service : Service) (use : LeaveUse) :
    Except Unknown Trace :=
  explainWith [edition] year scope service use

theorem floor_is_not_prorated (trace : Trace) :
    12 ≤ trace.completedMonths ∧ minimumWorkingDays trace = 12 :=
  ⟨trace.meetsThreshold, rfl⟩

end HukumID.Labor.AnnualLeave
