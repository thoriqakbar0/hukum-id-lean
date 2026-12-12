import HukumID.Source

namespace HukumID.Tax.PPN

structure Month where
  number : Nat
  valid : 1 ≤ number ∧ number ≤ 12
  deriving DecidableEq, Repr

/-- The externally supplied tax-point month, not an inferred invoice or payment date. -/
structure Period where
  year : Nat
  month : Month
  deriving DecidableEq, Repr

def Period.key (period : Period) : Nat :=
  period.year * 12 + (period.month.number - 1)

def Period.next (p : Period) : Period :=
  if h : p.month.number < 12 then ⟨p.year, ⟨p.month.number + 1, by omega⟩⟩
  else ⟨p.year + 1, ⟨1, by decide⟩⟩

theorem Period.next_key (p : Period) : p.next.key = p.key + 1 := by
  have := p.month.valid
  unfold next
  split <;> simp [key] <;> omega

def Period.parse? (text : String) : Option Period := do
  let [yearText, monthText] := text.splitOn "-" | none
  guard (yearText.length == 4 && monthText.length == 2)
  let year ← yearText.toNat?
  let month ← monthText.toNat?
  guard (year > 0)
  if valid : 1 ≤ month ∧ month ≤ 12 then some ⟨year, ⟨month, valid⟩⟩ else none

def Period.render (period : Period) : String :=
  let month := period.month.number
  let monthText := if month < 10 then s!"0{month}" else toString month
  s!"{period.year}-{monthText}"

inductive Regime where
  | ordinary
  | other
  deriving DecidableEq, Repr

/-- Supplied VAT-exclusive Harga Jual; no determination of DPP from gross receipts. -/
structure SellingPrice where
  rupiah : Nat
  deriving DecidableEq, Repr

structure Rate where
  percent : Nat
  deriving DecidableEq, Repr

def source (provision : String) (page : Nat) : Citation :=
  ⟨"UU 42/2009 (amending UU PPN)", provision,
    s!"https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf#page={page}"⟩

def baseSource : Citation := source "Pasal 1 angka 18" 5
def scopeSource : Citation := source "Pasal 4 ayat (1) huruf a" 9
def rateSource : Citation := source "Pasal 7 ayat (1)" 12
def calculationSource : Citation := source "Pasal 8A ayat (1)" 13
def commencementSource : Citation := source "Pasal II" 24
def exampleSource : Citation := source "Penjelasan Pasal 8A ayat (1), contoh a" 48

def supportedPeriod : Period := ⟨2010, ⟨4, by decide⟩⟩

/-- This window bounds checked software coverage, not the rate's statutory expiry. -/
def knownVersions : List (Version Rate) :=
  [⟨rateSource, ⟨supportedPeriod.key, some (supportedPeriod.key + 1)⟩, ⟨10⟩⟩]

inductive Unknown where
  | missingPeriod
  | unsupportedPeriod
  | missingRegime
  | unsupportedRegime
  | missingBase
  | noRateVersion
  | overlappingRateVersions
  | fractionalRupiah
  deriving DecidableEq, Repr

structure ExactPPN (base : SellingPrice) (rate : Rate) where
  rupiah : Nat
  exact : 100 * rupiah = base.rupiah * rate.percent
  deriving Repr

/-- Division is permitted only when the result is an exact whole rupiah. -/
def calculate (base : SellingPrice) (rate : Rate) :
    Except Unknown (ExactPPN base rate) :=
  if whole : (base.rupiah * rate.percent) % 100 = 0 then
    .ok ⟨base.rupiah * rate.percent / 100, by
      have division := Nat.mod_add_div (base.rupiah * rate.percent) 100
      omega⟩
  else
    .error .fractionalRupiah

structure Trace where
  period : Period
  suppliedBase : SellingPrice
  rateVersion : Version Rate
  amount : ExactPPN suppliedBase rateVersion.value
  sourceClauses : List Citation
  deriving Repr

/-- `ordinary` attests all scope facts stated by the CLI, including the cash-sale assumption. -/
def explainWith (versions : List (Version Rate)) (period : Option Period)
    (regime : Option Regime) (base : Option SellingPrice) : Except Unknown Trace := do
  let period ← match period with
    | none => .error .missingPeriod
    | some value => .ok value
  if period != supportedPeriod then throw .unsupportedPeriod
  let regime ← match regime with
    | none => .error .missingRegime
    | some value => .ok value
  if regime != .ordinary then throw .unsupportedRegime
  let base ← match base with
    | none => .error .missingBase
    | some value => .ok value
  let version ← match resolveAt versions period.key with
    | .noMatch => .error .noRateVersion
    | .ambiguous _ _ _ => .error .overlappingRateVersions
    | .one version => .ok version
  let amount ← calculate base version.value
  return ⟨period, base, version, amount,
    [baseSource, scopeSource, version.source, calculationSource,
      commencementSource, exampleSource]⟩

def explain (period : Option Period) (regime : Option Regime)
    (base : Option SellingPrice) : Except Unknown Trace :=
  explainWith knownVersions period regime base

/-- Every successful public trace carries the equality checked at the actual division. -/
theorem explain_exact (period : Option Period) (regime : Option Regime)
    (base : Option SellingPrice) (trace : Trace)
    (_success : explain period regime base = .ok trace) :
    100 * trace.amount.rupiah = trace.suppliedBase.rupiah * trace.rateVersion.value.percent :=
  trace.amount.exact

end HukumID.Tax.PPN
