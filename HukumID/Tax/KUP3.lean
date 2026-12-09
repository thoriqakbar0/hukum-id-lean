import HukumID.Source

namespace HukumID.Tax.KUP3

def filingSource : Citation :=
  ⟨"UU 6/1983 as amended by UU 28/2007; HPP-edition snapshot",
    "Pasal 3 ayat (3) huruf b–c, ayat (4)–(5)",
    "https://www.pajak.go.id/sites/default/files/2021-11/SDSN%20UU%20KUP%20stdtd%20UU%20HPP.pdf#page=6"⟩

inductive Taxpayer where
  | individual | entity
  deriving DecidableEq, Repr

/-- Statutory baseline expressed in whole months after the tax year ends.
It does not calculate a calendar date or decide whether a return is required. -/
def baselineMonths : Taxpayer → Nat
  | .individual => 3
  | .entity => 4

/-- Only a notice independently verified to meet the applicable requirements can
add months. This model does not check the notice or administrative exceptions. -/
inductive Extension where
  | none
  | verifiedNotice (additionalMonths : Nat) (withinCap : additionalMonths ≤ 2)
  deriving Repr

def limitMonths (kind : Taxpayer) : Extension → Nat
  | .none => baselineMonths kind
  | .verifiedNotice extra _ => baselineMonths kind + extra

theorem extension_bounded (kind : Taxpayer) (extension : Extension) :
    baselineMonths kind ≤ limitMonths kind extension ∧
    limitMonths kind extension ≤ baselineMonths kind + 2 := by
  cases extension with
  | none => simp [limitMonths]
  | verifiedNotice n h => exact ⟨Nat.le_add_right _ _, Nat.add_le_add_left h _⟩


def originalSource (provision : String) : Citation :=
  ⟨"UU 28/2007, Pasal I angka 4", provision,
    "https://www.peraturan.go.id/files/uu28-2007.pdf#page=11"⟩

inductive NoticeFacts where
  | notClaimed
  | claimedUnverified
  | externallyVerified (months : Nat)
  deriving Repr

inductive Unknown where
  | missingTaxpayer
  | missingNoticeFacts
  | unverifiedNotice
  | exceedsStatutoryCap
  deriving DecidableEq, Repr

structure Trace where
  taxpayer : Taxpayer
  baseline : Nat
  extensionMonths : Nat
  limit : Nat
  baselineSource : Citation
  noticeSource : Citation
  deriving Repr

def trace (t : Taxpayer) (e : Extension) : Trace :=
  let b := match t with
    | .individual => originalSource "KUP Pasal 3 ayat (3) huruf b"
    | .entity => originalSource "KUP Pasal 3 ayat (3) huruf c"
  let n := match e with
    | .none => 0
    | .verifiedNotice n _ => n
  ⟨t, baselineMonths t, n, limitMonths t e, b, originalSource "KUP Pasal 3 ayat (4)"⟩

/-- A historical statutory baseline in months after tax year end.
The caller determines taxpayer class and whether a claimed notice qualifies. -/
def explain (taxpayer : Option Taxpayer) (notice : Option NoticeFacts) : Except Unknown Trace := do
  let some t := taxpayer | throw .missingTaxpayer
  let some facts := notice | throw .missingNoticeFacts
  match facts with
  | .notClaimed => return trace t .none
  | .claimedUnverified => throw .unverifiedNotice
  | .externallyVerified n =>
    if h : n ≤ 2 then return trace t (.verifiedNotice n h) else throw .exceedsStatutoryCap

theorem trace_bounded (t : Taxpayer) (e : Extension) :
    (trace t e).baseline ≤ (trace t e).limit ∧
    (trace t e).limit ≤ (trace t e).baseline + 2 :=
  extension_bounded t e

end HukumID.Tax.KUP3
