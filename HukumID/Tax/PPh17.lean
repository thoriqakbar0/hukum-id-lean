import HukumID.Source

namespace HukumID.Tax.PPh17

def ratesSource : Citation :=
  ⟨"UU PPh as amended by UU 7/2021", "UU HPP Pasal 3 angka 7; UU PPh Pasal 17 ayat (1) huruf a",
    "https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=56"⟩

def roundingSource : Citation :=
  ⟨"UU PPh as amended by UU 7/2021", "UU PPh Pasal 17 ayat (4)",
    "https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=57"⟩

def effectiveSource : Citation :=
  ⟨"UU 7/2021", "Pasal 17 ayat (1)",
    "https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=103"⟩

/-- Input is already taxable income (PKP), not gross salary or turnover. -/
structure PKP where
  rupiah : Nat
  deriving DecidableEq, Repr

def rounded (x : PKP) : Nat := x.rupiah / 1000 * 1000

/-- A tranche of annual taxable income in whole rupiah.
The lower boundary is exclusive for nonzero lower bounds; the upper is inclusive. -/
structure Band where
  lower : Nat
  upper : Option Nat
  ratePercent : Nat
  deriving DecidableEq, Repr

def Band.base (b : Band) (n : Nat) : Nat :=
  match b.upper with
  | some ceiling => min n ceiling - b.lower
  | none => n - b.lower

def Band.amount (b : Band) (n : Nat) : Nat :=
  b.base n * b.ratePercent / 100

def bands : List Band :=
  [⟨0, some 60_000_000, 5⟩,
   ⟨60_000_000, some 250_000_000, 15⟩,
   ⟨250_000_000, some 500_000_000, 25⟩,
   ⟨500_000_000, some 5_000_000_000, 30⟩,
   ⟨5_000_000_000, none, 35⟩]

structure Line where
  band : Band
  baseRupiah : Nat
  amountRupiah : Nat
  deriving DecidableEq, Repr

def lines (pkp : PKP) : List Line :=
  bands.map fun b => ⟨b, b.base (rounded pkp), b.amount (rounded pkp)⟩

def lineTotal (xs : List Line) : Nat :=
  (xs.map Line.amountRupiah).sum

/-- Historical marginal schedule; the same computed tranches power the public trace. -/
def hppTax (x : PKP) : Nat := lineTotal (lines x)

/-- Explicitly catalog only the first tax year for this version in this MVP.
The true upper validity limit is not asserted by this deliberately narrow interface. -/
def supportedYear : Nat := 2022

def knownVersions : List (Version (PKP → Nat)) :=
  [⟨ratesSource, ⟨supportedYear, some (supportedYear + 1)⟩, hppTax⟩]

def forYear (year : Nat) (pkp : PKP) : Option Nat :=
  match resolveAt knownVersions year with
  | .one v => some (v.value pkp)
  | _ => none

theorem rounded_le (x : PKP) : rounded x ≤ x.rupiah := by
  unfold rounded
  omega

theorem rounded_gap (x : PKP) : x.rupiah - rounded x < 1000 := by
  unfold rounded
  omega

private theorem Band.base_mono (b : Band) {x y : Nat} (h : x ≤ y) :
    b.base x ≤ b.base y := by
  unfold Band.base
  split <;> omega

private theorem Band.amount_mono (b : Band) {x y : Nat} (h : x ≤ y) :
    b.amount x ≤ b.amount y := by
  have hm := Nat.mul_le_mul_right b.ratePercent (b.base_mono h)
  unfold Band.amount
  omega

private theorem bands_mono (bs : List Band) {x y : Nat} (h : x ≤ y) :
    (bs.map (fun b => b.amount x)).sum ≤ (bs.map (fun b => b.amount y)).sum := by
  induction bs with
  | nil => simp
  | cons b rest ih =>
    simp only [List.map_cons, List.sum_cons]
    exact Nat.add_le_add (b.amount_mono h) ih

theorem hppTax_monotone {x y : PKP} (h : x.rupiah ≤ y.rupiah) :
    hppTax x ≤ hppTax y := by
  have hn : rounded x ≤ rounded y := by
    unfold rounded
    omega
  simpa only [hppTax, lineTotal, lines, List.map_map, Function.comp_def] using bands_mono bands hn

theorem hppTax_zero : hppTax ⟨0⟩ = 0 := by decide

end HukumID.Tax.PPh17
