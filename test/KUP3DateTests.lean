import HukumID.Tax.KUP3Date

open HukumID.Tax.KUP3Date Std.Time

example : baseline = date("2023-04-30") := by rfl
example : cap = date("2023-06-30") := by rfl
example : date("2023-01-31").addMonthsClip 1 = date("2023-02-28") := by rfl
example : date("2024-01-31").addMonthsClip 1 = date("2024-02-29") := by rfl
example : date("2024-02-29").addMonthsClip 12 = date("2025-02-28") := by rfl
example : (explain yearEnd (some (.verified (baseline.subDays 1) cap))).isOk = true := by rfl
example : (explain yearEnd (some (.verified baseline cap))).isOk = true := by rfl
example : explain yearEnd none = .error .missingNoticeFacts := by rfl
example : explain yearEnd (some .unverified) = .error .unverifiedNotice := by rfl
example : explain yearEnd (some (.verified yearEnd cap)) =
    .error .receiptOutsideScope := by rfl
example : explain yearEnd (some (.verified cap cap)) = .error .lateNotice := by rfl
example : explain yearEnd (some (.verified baseline baseline)) =
    .error .throughDateNotAfterBaseline := by rfl
example : explain yearEnd (some (.verified baseline (cap.addDays 1))) =
    .error .exceedsStatutoryCap := by rfl
example : explain (yearEnd.addDays 1) (some .notClaimed) =
    .error .missingCalendarCoverage := by rfl
