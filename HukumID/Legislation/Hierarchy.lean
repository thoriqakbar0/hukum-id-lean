import HukumID.Source

namespace HukumID.Legislation

def hierarchySource : Citation :=
  ⟨"UU 12/2011", "Pasal 7 ayat (1)–(2)",
    "https://peraturan.bpk.go.id/Details/39188/uu-no-12-tahun-2011"⟩

def recognitionSource : Citation :=
  ⟨"UU 12/2011", "Pasal 8 ayat (2)",
    "https://peraturan.bpk.go.id/Details/39188/uu-no-12-tahun-2011"⟩

/-- Article 7(1)'s seven levels only; UU and Perppu share one level. -/
inductive Level where
  | uud1945 | tapMpr | uuPerppu | pp | perpres | perdaProvinsi | perdaKabKota
  deriving DecidableEq, Repr

def rank : Level → Nat
  | .uud1945 => 0
  | .tapMpr => 1
  | .uuPerppu => 2
  | .pp => 3
  | .perpres => 4
  | .perdaProvinsi => 5
  | .perdaKabKota => 6

def higher (a b : Level) : Prop := rank a < rank b

instance (a b : Level) : Decidable (higher a b) :=
  inferInstanceAs (Decidable (rank a < rank b))

theorem higher_irrefl (a : Level) : ¬ higher a a := Nat.lt_irrefl _
theorem higher_trans {a b c : Level} (ab : higher a b) (bc : higher b c) :
    higher a c := Nat.lt_trans ab bc

theorem rank_injective {a b : Level} : rank a = rank b → a = b := by
  cases a <;> cases b <;> decide

/-- Article 8(2) criterion, only for regulations already in Article 8(1)'s
scope. The predicates represent separately established legal facts.
This does not assign an Article 7 rank or decide a conflict. -/
def recognitionCriterion (orderedByHigher basedOnAuthority : Prop) : Prop :=
  orderedByHigher ∨ basedOnAuthority

theorem recognition_from_authority {a b : Prop} (h : b) :
    recognitionCriterion a b := Or.inr h

theorem recognition_from_order {a b : Prop} (h : a) :
    recognitionCriterion a b := Or.inl h

theorem recognition_neither {a b : Prop} (ha : ¬ a) (hb : ¬ b) :
    ¬ recognitionCriterion a b := by
  intro h
  exact h.elim ha hb

end HukumID.Legislation
