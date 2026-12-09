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

end HukumID.Tax.KUP3
