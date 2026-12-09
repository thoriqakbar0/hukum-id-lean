import HukumID.Source

namespace HukumID.Tax.KUP43AHistory

/-- Date and minute in WIB; the source documents do not establish seconds. -/
structure Stamp where
  year : Nat
  month : Nat
  day : Nat
  hour : Nat := 0
  minute : Nat := 0
  deriving Repr

private def leap (y : Nat) : Bool :=
  y % 400 == 0 || (y % 4 == 0 && y % 100 != 0)

private def daysInMonth (y m : Nat) : Nat :=
  match m with
  | 2 => if leap y then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

def Stamp.key (d : Stamp) : Nat :=
  ((((d.year * 100 + d.month) * 100 + d.day) * 100 + d.hour) * 100 + d.minute)

def Stamp.valid (d : Stamp) : Bool :=
  decide (0 < d.year ∧ d.year ≤ 9999 ∧ 0 < d.month ∧ d.month ≤ 12 ∧
    0 < d.day ∧ d.day ≤ daysInMonth d.year d.month ∧ d.hour < 24 ∧ d.minute < 60)

def predecessorText : Citation :=
  ⟨"UU 28/2007", "Pasal I angka 57, inserting KUP Pasal 43A, PDF p. 57",
    "https://www.peraturan.go.id/files/uu28-2007.pdf#page=57"⟩

def predecessorCommencement : Citation :=
  ⟨"UU 28/2007", "Pasal II angka 3, effective 1 January 2008, PDF p. 59",
    "https://www.peraturan.go.id/files/uu28-2007.pdf#page=59"⟩

def enactedText : Citation :=
  ⟨"UU 7/2021", "Pasal 2 angka 13; KUP Pasal 43A, PDF pp. 28–29",
    "https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=28"⟩

def promulgation : Citation :=
  ⟨"UU 7/2021", "Pasal 19 and promulgation block, PDF pp. 103–104",
    "https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=103"⟩

def courtOrder : Citation :=
  ⟨"Putusan MK 83/PUU-XXI/2023", "Amar items 2 and 3, PDF pp. 257–258",
    "https://s.mkri.id/public/content/persidangan/putusan/putusan_mkri_9609_1707811688.pdf#page=257"⟩

def pronouncementSource : Citation :=
  ⟨"Putusan MK 83/PUU-XXI/2023", "Closing block: public pronouncement completed at 14:54 WIB, PDF p. 276",
    "https://s.mkri.id/public/content/persidangan/putusan/putusan_mkri_9609_1707811688.pdf#page=276"⟩

inductive Edition where
  | predecessorSource
  | hppSource
  | hppWithRecordedRuling
  deriving DecidableEq, Repr

/-- Pointer to source conditions, never a Boolean about the legality of a real act. -/
inductive Condition where
  | para1NoCoerciveMeasuresInPreliminaryExamination
  | para4LimitsOnDelegationCoerciveMeasuresAndTaxpayerRights
  deriving DecidableEq, Repr

structure Evidence where
  base : Citation
  dating : Citation
  ruling : Option (Citation × Citation × List Condition)
  deriving Repr

def evidence : Edition → Evidence
  | .predecessorSource => ⟨predecessorText, predecessorCommencement, none⟩
  | .hppSource => ⟨enactedText, promulgation, none⟩
  | .hppWithRecordedRuling =>
    ⟨enactedText, promulgation, some (courtOrder, pronouncementSource,
      [.para1NoCoerciveMeasuresInPreliminaryExamination,
       .para4LimitsOnDelegationCoerciveMeasuresAndTaxpayerRights])⟩

/-- The first supported predecessor day, not the statutory commencement date. -/
def firstCatalogMinute : Stamp := ⟨2021, 10, 28, 0, 0⟩
def promulgationDay : Stamp := ⟨2021, 10, 29, 0, 0⟩
/-- The day after recorded promulgation; do not guess an intraday time. -/
def firstHppMinute : Stamp := ⟨2021, 10, 30, 0, 0⟩
def courtMinute : Stamp := ⟨2024, 2, 13, 14, 54⟩
/-- A deliberately bounded historical demonstration, not an expiry date. -/
def endCatalogMinute : Stamp := ⟨2024, 2, 14, 0, 0⟩

def versions : List (Version Edition) :=
  [⟨predecessorText, ⟨firstCatalogMinute.key, some promulgationDay.key⟩, .predecessorSource⟩,
   ⟨enactedText, ⟨firstHppMinute.key, some courtMinute.key⟩, .hppSource⟩,
   ⟨courtOrder, ⟨courtMinute.key, some endCatalogMinute.key⟩, .hppWithRecordedRuling⟩]

inductive Unknown where
  | invalidStamp
  | outsideSnapshot
  | indeterminateCommencementTime
  | missingEvidence
  | overlappingEvidence
  | inconsistentEdition
  deriving DecidableEq, Repr

/-- Select evidence recorded in this bounded fixture, not law applicable to a case.
If the known ruling entry is missing, the resolver will not silently use the old text. -/
def select (records : List (Version Edition)) (d : Stamp) : Except Unknown Edition :=
  let k := d.key
  if !d.valid then .error .invalidStamp
  else if k < firstCatalogMinute.key || k ≥ endCatalogMinute.key then .error .outsideSnapshot
  else if promulgationDay.key ≤ k && k < firstHppMinute.key then
    .error .indeterminateCommencementTime
  else match resolveAt records k with
    | .noMatch => .error .missingEvidence
    | .ambiguous .. => .error .overlappingEvidence
    | .one v =>
      let (expected, source) :=
        if k < promulgationDay.key then (Edition.predecessorSource, predecessorText)
        else if k < courtMinute.key then (.hppSource, enactedText)
        else (.hppWithRecordedRuling, courtOrder)
      if v.value != expected || v.source != source
        then .error .inconsistentEdition else .ok v.value

/-- The whole promulgation day abstains regardless of the supplied inventory. -/
theorem select_indeterminate_on_promulgation_day (records : List (Version Edition)) (d : Stamp)
    (valid : d.valid = true) (lower : promulgationDay.key ≤ d.key)
    (upper : d.key < firstHppMinute.key) :
    select records d = .error .indeterminateCommencementTime := by
  have start : ¬d.key < firstCatalogMinute.key := by
    have : firstCatalogMinute.key < promulgationDay.key := by decide
    omega
  have stop : ¬d.key ≥ endCatalogMinute.key := by
    have : firstHppMinute.key < endCatalogMinute.key := by decide
    omega
  simp [select, valid, start, stop, lower, upper]

/-- A successful in-scope selection cannot fall back to the unconditioned source
at or after the recorded court minute, even with a modified input inventory. -/
theorem select_requires_court_source (records : List (Version Edition)) (d : Stamp)
    (valid : d.valid = true) (start : firstCatalogMinute.key ≤ d.key)
    (stop : d.key < endCatalogMinute.key) (after : courtMinute.key ≤ d.key)
    {outcome : Edition} (success : select records d = .ok outcome) :
    ∃ v, resolveAt records d.key = .one v ∧
      v.source = courtOrder ∧ v.value = .hppWithRecordedRuling := by
  have notBefore := Nat.not_lt.mpr after
  have notBeforeStart := Nat.not_lt.mpr start
  have notAfterEnd := Nat.not_le_of_lt stop
  have notBeforePromulgation : ¬d.key < promulgationDay.key := by
    have : promulgationDay.key < courtMinute.key := by decide
    omega
  have notBeforeHpp : ¬d.key < firstHppMinute.key := by
    have : firstHppMinute.key < courtMinute.key := by decide
    omega
  cases h : resolveAt records d.key with
  | noMatch | ambiguous =>
    simp [select, valid, notBeforeStart, notAfterEnd, notBeforeHpp, h] at success
  | one v =>
    by_cases sourceOK : v.source = courtOrder <;>
      by_cases editionOK : v.value = .hppWithRecordedRuling
    · exact ⟨v, rfl, sourceOK, editionOK⟩
    all_goals
      simp [select, valid, notBeforeStart, notAfterEnd, notBefore, notBeforePromulgation, notBeforeHpp, h, sourceOK, editionOK] at success

def asOf (d : Stamp) : Except Unknown Evidence :=
  (select versions d).map evidence

end HukumID.Tax.KUP43AHistory
