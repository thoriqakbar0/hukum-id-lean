import HukumID.Tax.KUP3
import Std.Time

namespace HukumID.Tax.KUP3Date

open Std.Time

def yearEnd : PlainDate := ⟨2022, 12, 31, by decide⟩

def baseline : PlainDate :=
  yearEnd.addMonthsClip (Int.ofNat (KUP3.baselineMonths .entity))

def cap : PlainDate :=
  baseline.addMonthsClip 2

def dayKey (date : PlainDate) : Int := date.toDaysSinceUNIXEpoch.toInt

inductive NoticeFacts where
  | notClaimed
  | unverified
  | verified (receiptWIB throughDate : PlainDate)
  deriving DecidableEq, Repr

inductive Unknown where
  | missingCalendarCoverage
  | missingNoticeFacts
  | unverifiedNotice
  | receiptOutsideScope
  | lateNotice
  | throughDateNotAfterBaseline
  | exceedsStatutoryCap
  deriving DecidableEq, Repr

structure Trace where
  endDate : PlainDate
  baselineDate : PlainDate
  capDate : PlainDate
  deadline : PlainDate
  notice : NoticeFacts
  deriving DecidableEq, Repr

def sources : List Citation := [
  KUP3.originalSource "KUP Pasal 3 ayat (3) huruf c, ayat (4), ayat (5)",
  ⟨"PER-21/PJ/2009", "Pasal 2, 4–6",
    "https://jdih.kemenkeu.go.id/api/download/fulltext/2009/21~PJ~2009Per.htm"⟩,
  ⟨"PMK 243/PMK.03/2014", "Pasal 9(2), 12–16",
    "https://jdih.kemenkeu.go.id/api/download/fulltext/2014/243~PMK.03~2014Per.htm"⟩,
  ⟨"PMK 9/PMK.03/2018", "Pasal I angka 8, inserting Pasal 16A(1)",
    "https://jdih.kemenkeu.go.id/api/download/fulltext/2018/9~PMK.03~2018Per.pdf#page=14"⟩,
  ⟨"DJP SP-17/2023, 2 May 2023", "2022 entity annual SPT deadline, 30 April 2023",
    "https://pajak.go.id/id/siaran-pers/kinerja-penyampaian-spt-tahunan-badan-30-april-2023"⟩]

/-- Ordinary full-calendar-year 2022 entity, first notice, no special relief.
Verification is external and includes the effective WIB receipt date and requested through-date. -/
def explain (endDate : PlainDate) (notice : Option NoticeFacts) : Except Unknown Trace :=
  if endDate != yearEnd then .error .missingCalendarCoverage
  else match notice with
  | none => .error .missingNoticeFacts
  | some .notClaimed => .ok ⟨endDate, baseline, cap, baseline, .notClaimed⟩
  | some .unverified => .error .unverifiedNotice
  | some (.verified receipt throughDate) =>
    if dayKey receipt ≤ dayKey yearEnd then .error .receiptOutsideScope
    else if dayKey receipt > dayKey baseline then .error .lateNotice
    else if dayKey throughDate ≤ dayKey baseline then .error .throughDateNotAfterBaseline
    else if dayKey throughDate > dayKey cap then .error .exceedsStatutoryCap
    else .ok ⟨endDate, baseline, cap, throughDate, .verified receipt throughDate⟩

theorem successful_notice_boundary (endDate receipt throughDate : PlainDate) (result : Trace)
    (success : explain endDate (some (.verified receipt throughDate)) = .ok result) :
    dayKey yearEnd < dayKey receipt ∧ dayKey receipt ≤ dayKey baseline := by
  by_cases scope : endDate = yearEnd
  · by_cases early : dayKey receipt ≤ dayKey yearEnd
    · simp [explain, scope, early] at success
    · by_cases late : dayKey receipt > dayKey baseline
      · simp [explain, scope, early, late] at success
      · omega
  · simp [explain, scope] at success

end HukumID.Tax.KUP3Date
