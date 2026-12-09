import HukumID.Source
namespace HukumID.Legislation.ReferenceLint

/-- A deliberately curated snapshot entry. Absence is evidence only where the
target's scoped inventory has independently been established complete. -/
structure Reference where
  source : Citation
  target : String
  deriving Repr

inductive Status where
  | resolved | targetNotInSnapshot | targetOutsideCoverage | duplicateTarget
  deriving DecidableEq, Repr

def classify (inventory : List String) (completeScope : List String) (r : Reference) : Status :=
  match inventory.filter (· == r.target) with
  | [] => if completeScope.contains r.target then .targetNotInSnapshot else .targetOutsideCoverage
  | [_] => .resolved
  | _ :: _ :: _ => .duplicateTarget

def uu12Art7Para1 : String := "ID:UU:2011:12:7:1"
def uu12Art8Para1 : String := "ID:UU:2011:12:8:1"

/-- Real, manually transcribed reference from the original 2011 text.
Not a claim about every reference in either provision. -/
def realReference : Reference :=
  ⟨⟨"UU 12/2011", "Pasal 8 ayat (1)",
    "https://jdih.kemenkeu.go.id/api/download/fulltext/2011/12TAHUN2011UU.pdf#page=7"⟩,
   uu12Art7Para1⟩

def originalSnapshot : List String := [uu12Art7Para1, uu12Art8Para1]
def pilotScope : List String := [uu12Art7Para1, uu12Art8Para1]

/-- Synthetic deletion, not an enacted amendment or reported drafting fault. -/
def simulatedDraft : List String := originalSnapshot.filter (· != uu12Art7Para1)

theorem original_resolves : classify originalSnapshot pilotScope realReference = .resolved := by decide
theorem removal_breaks : classify simulatedDraft pilotScope realReference = .targetNotInSnapshot := by decide

end HukumID.Legislation.ReferenceLint
