import HukumID.Source

namespace HukumID.Tax.PPh17

def ratesSource : Citation :=
  ⟨"UU PPh as amended by UU 7/2021", "UU HPP Pasal 3 angka 7; UU PPh Pasal 17 ayat (1) huruf a",
    "https://www.pajak.go.id/sites/default/files/2021-12/Salinan%20UU%20Nomor%207%20Tahun%202021.pdf#page=56"⟩

def roundingSource : Citation :=
  ⟨"UU PPh as amended by UU 7/2021", "UU PPh Pasal 17 ayat (4)",
    "https://www.pajak.go.id/sites/default/files/2021-12/Salinan%20UU%20Nomor%207%20Tahun%202021.pdf#page=57"⟩

def effectiveSource : Citation :=
  ⟨"UU 7/2021", "Pasal 17 ayat (1)",
    "https://www.pajak.go.id/sites/default/files/2021-12/Salinan%20UU%20Nomor%207%20Tahun%202021.pdf"⟩

/-- Input is already taxable income (PKP), not gross salary or turnover. -/
structure PKP where
  rupiah : Nat
  deriving DecidableEq, Repr

def rounded (x : PKP) : Nat := x.rupiah / 1000 * 1000

/-- Marginal calculation on PKP rounded to Rp1,000; output in whole rupiah.
Only the domestic individual schedule in the cited HPP text is modeled. -/
def hppTax (x : PKP) : Nat :=
  let n := rounded x
  min n 60_000_000 / 20
    + min (n - 60_000_000) 190_000_000 * 15 / 100
    + min (n - 250_000_000) 250_000_000 / 4
    + min (n - 500_000_000) 4_500_000_000 * 30 / 100
    + (n - 5_000_000_000) * 35 / 100

/-- Explicitly catalog only the first tax year for this version in this MVP.
The true upper validity limit is not asserted by this deliberately narrow interface. -/
def knownVersions : List (Version (PKP → Nat)) :=
  [⟨ratesSource, ⟨2022, some 2023⟩, hppTax⟩]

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

private theorem min_right_mono {a b : Nat} (c : Nat) (h : a ≤ b) :
    min a c ≤ min b c := by omega

private theorem div20_mono {a b : Nat} (h : a ≤ b) : a / 20 ≤ b / 20 := by omega
private theorem div4_mono {a b : Nat} (h : a ≤ b) : a / 4 ≤ b / 4 := by omega
private theorem div100_mono {a b : Nat} (h : a ≤ b) : a / 100 ≤ b / 100 := by omega

theorem hppTax_monotone {x y : PKP} (h : x.rupiah ≤ y.rupiah) :
    hppTax x ≤ hppTax y := by
  have hn : rounded x ≤ rounded y := by
    unfold rounded
    omega
  have h1 := div20_mono (min_right_mono 60_000_000 hn)
  have h2 := div100_mono (Nat.mul_le_mul_right 15
    (min_right_mono 190_000_000 (Nat.sub_le_sub_right hn 60_000_000)))
  have h3 := div4_mono (min_right_mono 250_000_000 (Nat.sub_le_sub_right hn 250_000_000))
  have h4 := div100_mono (Nat.mul_le_mul_right 30
    (min_right_mono 4_500_000_000 (Nat.sub_le_sub_right hn 500_000_000)))
  have h5 := div100_mono (Nat.mul_le_mul_right 35 (Nat.sub_le_sub_right hn 5_000_000_000))
  exact Nat.add_le_add (Nat.add_le_add (Nat.add_le_add (Nat.add_le_add h1 h2) h3) h4) h5

theorem hppTax_zero : hppTax ⟨0⟩ = 0 := by decide

end HukumID.Tax.PPh17
