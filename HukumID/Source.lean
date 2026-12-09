import Std

namespace HukumID

/-- Stable reference to a provision in a particular source instrument. -/
structure Citation where
  instrument : String
  provision : String
  officialUrl : String
  deriving DecidableEq, Repr

/-- An inclusive lower and exclusive upper bound in an ordered time index.
Use tax years only with tax-year windows; do not mix calendar dates and tax years. -/
structure Window where
  startInclusive : Nat
  endExclusive : Option Nat
  deriving Repr

def Window.contains (w : Window) (t : Nat) : Bool :=
  decide (w.startInclusive ≤ t) &&
    (match w.endExclusive with
    | none => true
    | some e => decide (t < e))

structure Version (α : Type) where
  source : Citation
  window : Window
  value : α
  deriving Repr

inductive Resolution (α : Type) where
  | noMatch
  | one (version : Version α)
  | ambiguous (first second : Version α) (more : List (Version α))
  deriving Repr

/-- Never silently use the first matching version. No match is not a legal conclusion. -/
def resolveAt (versions : List (Version α)) (t : Nat) : Resolution α :=
  match versions.filter (fun v => v.window.contains t) with
  | [] => .noMatch
  | [v] => .one v
  | a :: b :: rest => .ambiguous a b rest

theorem start_included (s e : Nat) (h : s < e) :
    Window.contains ⟨s, some e⟩ s = true := by
  simp [Window.contains, h]

theorem end_excluded (s e : Nat) : Window.contains ⟨s, some e⟩ e = false := by
  simp [Window.contains]

theorem resolve_empty (t : Nat) : resolveAt ([] : List (Version Nat)) t = .noMatch := rfl

end HukumID
