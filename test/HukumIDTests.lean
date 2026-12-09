import HukumID

open HukumID HukumID.Legislation HukumID.Tax.PPh17

example : higher .uud1945 .tapMpr := by decide
example : higher .tapMpr .uuPerppu := by decide
example : higher .uuPerppu .pp := by decide
example : higher .pp .perpres := by decide
example : higher .perpres .perdaProvinsi := by decide
example : higher .perdaProvinsi .perdaKabKota := by decide
example : ¬ higher .perdaKabKota .uuPerppu := by decide

example : rounded ⟨59_999_999⟩ = 59_999_000 := by decide
example : hppTax ⟨59_999_999⟩ = 2_999_950 := by decide
example : hppTax ⟨60_000_000⟩ = 3_000_000 := by decide
example : hppTax ⟨60_000_999⟩ = 3_000_000 := by decide
example : hppTax ⟨60_001_000⟩ = 3_000_150 := by decide
example : hppTax ⟨249_999_000⟩ = 31_499_850 := by decide
example : hppTax ⟨250_000_000⟩ = 31_500_000 := by decide
example : hppTax ⟨250_001_000⟩ = 31_500_250 := by decide
example : hppTax ⟨499_999_000⟩ = 93_999_750 := by decide
example : hppTax ⟨500_000_000⟩ = 94_000_000 := by decide
example : hppTax ⟨500_001_000⟩ = 94_000_300 := by decide
example : hppTax ⟨4_999_999_000⟩ = 1_443_999_700 := by decide
example : hppTax ⟨5_000_000_000⟩ = 1_444_000_000 := by decide
example : hppTax ⟨5_000_001_000⟩ = 1_444_000_350 := by decide
example : forYear 2021 ⟨60_000_000⟩ = none := rfl
example : forYear 2022 ⟨60_000_000⟩ = some 3_000_000 := by decide
example : forYear 2023 ⟨60_000_000⟩ = none := rfl

example :
    let v : Version Nat := ⟨ratesSource, ⟨2022, some 2023⟩, 1⟩
    resolveAt [v, v] 2022 = .ambiguous v v [] := rfl

open HukumID.Legislation.ReferenceLint in
example : classify originalSnapshot pilotScope { realReference with target := "unindexed" } =
    .targetOutsideCoverage := by decide

open HukumID.Legislation.ReferenceLint in
example : classify (uu12Art7Para1 :: originalSnapshot) pilotScope realReference =
    .duplicateTarget := by decide

open HukumID.Tax.HPPIndex in
example : kup.map Amendment.number = List.range' 1 19 := by decide

open HukumID.Tax.HPPIndex in
example : pph.map Amendment.number = List.range' 1 11 := by decide

open HukumID.Tax.HPPIndex in
example : kup.any (fun x => x.number == 17 && x.targets == ["Pasal 44C", "Pasal 44D"]) = true := by decide

open HukumID.Tax.KUP3 in
example : limitMonths .individual .none = 3 := rfl

open HukumID.Tax.KUP3 in
example : limitMonths .entity .none = 4 := rfl

open HukumID.Tax.KUP3 in
example : limitMonths .individual (.verifiedNotice 2 (by decide)) = 5 := rfl

open HukumID.Tax.KUP3 in
example : ¬ (3 : Nat) ≤ 2 := by decide

-- Source-derived independent controls for trace output (UU HPP PDF pp. 56–57).
-- 60 million at 5%; the next full thousand contributes 150, not 50 or 0.
private def traceAmounts (n : Nat) : Option (Nat × Nat × List Nat) :=
  (explain (some 2022) (some .ordinaryDomesticIndividualFullYear) (some ⟨n⟩)).toOption.map
    (fun t => (t.roundedPKPRupiah, t.totalRupiah, t.tranches.map Line.amountRupiah))

example : traceAmounts 60_000_999 = some (60_000_000, 3_000_000, [3_000_000, 0, 0, 0, 0]) := by decide
example : traceAmounts 60_001_000 = some (60_001_000, 3_000_150, [3_000_000, 150, 0, 0, 0]) := by decide
example : traceAmounts 5_000_001_000 =
    some (5_000_001_000, 1_444_000_350, [3_000_000, 28_500_000, 62_500_000, 1_350_000_000, 350]) := by decide
example : (explain (some 2022) (some .ordinaryDomesticIndividualFullYear) none).toOption = none := rfl
example : explain (some 2022) (some .ordinaryDomesticIndividualFullYear) none = .error .missingPKP := rfl
example : explain (some 2023) (some .ordinaryDomesticIndividualFullYear) (some ⟨0⟩) =
    .error .unsupportedTaxYear := rfl
example : explain (some 2022) (some .outsideModel) (some ⟨0⟩) = .error .unsupportedScope := rfl
example : explain (some 2022) none (some ⟨0⟩) = .error .missingScope := rfl
example : explain none none none = .error .missingTaxYear := rfl

-- Source-derived cases: KUP Pasal 3(3)(b–c) and (4).
namespace KUPTraceTests
open HukumID.Tax.KUP3

private def result (k : Taxpayer) (f : NoticeFacts) : Option (Nat × Nat × Nat) :=
  (explain (some k) (some f)).toOption.map (fun t => (t.baseline, t.extensionMonths, t.limit))

example : result .individual .notClaimed = some (3, 0, 3) := by decide
example : result .entity .notClaimed = some (4, 0, 4) := by decide
example : result .individual (.externallyVerified 1) = some (3, 1, 4) := by decide
example : result .individual (.externallyVerified 2) = some (3, 2, 5) := by decide
example : result .entity (.externallyVerified 2) = some (4, 2, 6) := by decide
example : explain (some .entity) (some (.externallyVerified 3)) = .error .exceedsStatutoryCap := rfl
example : explain (some .entity) (some .claimedUnverified) = .error .unverifiedNotice := rfl
example : explain (some .entity) none = .error .missingNoticeFacts := rfl
example : explain none (some .notClaimed) = .error .missingTaxpayer := rfl
end KUPTraceTests

namespace KUP43AHistoryTests
open HukumID HukumID.Tax.KUP43AHistory

example : select versions ⟨2021, 10, 27, 23, 59⟩ = .error .outsideSnapshot := rfl
example : select versions firstCatalogMinute = .ok .predecessorSource := rfl
example : select versions ⟨2021, 10, 28, 23, 59⟩ = .ok .predecessorSource := rfl
example : select versions ⟨2021, 10, 29, 0, 0⟩ = .error .indeterminateCommencementTime := rfl
example : select versions ⟨2021, 10, 29, 12, 0⟩ = .error .indeterminateCommencementTime := rfl
example : select versions ⟨2021, 10, 29, 23, 59⟩ = .error .indeterminateCommencementTime := rfl
example : select versions firstHppMinute = .ok .hppSource := rfl
example : (asOf firstCatalogMinute).map (·.base) = .ok predecessorText := rfl
example : (asOf ⟨2021, 10, 28, 23, 59⟩).map (·.dating) =
    .ok predecessorCommencement := rfl
example : (asOf ⟨2021, 10, 29, 0, 0⟩).map (·.base) =
    .error .indeterminateCommencementTime := rfl
example : (asOf ⟨2021, 10, 29, 12, 0⟩).map (·.base) =
    .error .indeterminateCommencementTime := rfl
example : (asOf ⟨2021, 10, 29, 23, 59⟩).map (·.base) =
    .error .indeterminateCommencementTime := rfl
example : (asOf firstHppMinute).map (·.base) = .ok enactedText := rfl
example : (asOf ⟨2021, 10, 27, 23, 59⟩).map (·.base) = .error .outsideSnapshot := rfl
example : (asOf ⟨2021, 10, 29, 24, 0⟩).map (·.base) = .error .invalidStamp := rfl
example : (asOf ⟨2021, 2, 29, 12, 0⟩).map (·.base) = .error .invalidStamp := rfl
example : (asOf ⟨2021, 10, 0, 12, 0⟩).map (·.base) = .error .invalidStamp := rfl

private def predecessorRecord : Version Edition :=
  ⟨predecessorText, ⟨firstCatalogMinute.key, some endCatalogMinute.key⟩, .predecessorSource⟩
private def hppRecord : Version Edition :=
  ⟨enactedText, ⟨firstCatalogMinute.key, some endCatalogMinute.key⟩, .hppSource⟩

example : select [] firstCatalogMinute = .error .missingEvidence := rfl
example : select [] firstHppMinute = .error .missingEvidence := rfl
example : select [predecessorRecord, hppRecord] firstCatalogMinute =
    .error .overlappingEvidence := rfl
example : select [hppRecord, predecessorRecord] firstCatalogMinute =
    .error .overlappingEvidence := rfl
example : select [predecessorRecord, hppRecord] firstHppMinute =
    .error .overlappingEvidence := rfl
example : select [hppRecord, predecessorRecord] firstHppMinute =
    .error .overlappingEvidence := rfl
example : select [hppRecord] firstCatalogMinute = .error .inconsistentEdition := rfl
example : select [predecessorRecord] firstHppMinute = .error .inconsistentEdition := rfl
example : select [⟨enactedText, predecessorRecord.window, .predecessorSource⟩]
    firstCatalogMinute = .error .inconsistentEdition := rfl
example : select [⟨predecessorText, hppRecord.window, .hppSource⟩]
    firstHppMinute = .error .inconsistentEdition := rfl
example : select [] ⟨2021, 10, 29, 12, 0⟩ = .error .indeterminateCommencementTime := rfl
example : select [predecessorRecord, hppRecord] ⟨2021, 10, 29, 12, 0⟩ =
    .error .indeterminateCommencementTime := rfl
example : select versions ⟨2024, 2, 13, 14, 53⟩ = .ok .hppSource := rfl
example : select versions courtMinute = .ok .hppWithRecordedRuling := rfl
example : select versions ⟨2024, 2, 13, 23, 59⟩ = .ok .hppWithRecordedRuling := rfl
example : select versions endCatalogMinute = .error .outsideSnapshot := rfl
example : select versions ⟨2024, 2, 30, 12, 0⟩ = .error .invalidStamp := rfl
example : select [] courtMinute = .error .missingEvidence := rfl
example : select (versions ++ versions) courtMinute = .error .overlappingEvidence := rfl
example :
    select [⟨enactedText, ⟨firstCatalogMinute.key, some endCatalogMinute.key⟩, .hppSource⟩] courtMinute =
      .error .inconsistentEdition := rfl
example :
    select [⟨enactedText, ⟨courtMinute.key, some endCatalogMinute.key⟩, .hppWithRecordedRuling⟩] courtMinute =
      .error .inconsistentEdition := rfl
example : (evidence .hppWithRecordedRuling).base = enactedText := rfl
example : (evidence .hppWithRecordedRuling).ruling.map (fun (_, _, conditions) => conditions.length) =
    some 2 := rfl
end KUP43AHistoryTests

namespace HukumID.Tax.PPhAnnualBalance.Tests

private def facts (credits : CreditEvidence) : Facts :=
  ⟨some 2022, some .ordinaryDomesticIndividualFullYear, some ⟨74_575_000⟩, credits⟩

private def run (rupiah : Nat) : Except Abstention Trace :=
  explain (facts (.verified ⟨2022, rupiah⟩))

-- DJP Konsultan Contoh 1 supplies all four expected figures independently.
example : (run 2_148_000).toOption.map
    (fun trace => (trace.schedule.totalRupiah, trace.balance)) =
    some (5_186_250, .shortfall 3_038_250) := by decide +kernel

example : (run 5_186_249).toOption.map Trace.balance = some (.shortfall 1) := by decide
example : (run 5_186_250).toOption.map Trace.balance = some .exact := by decide
example : (run 5_186_251).toOption.map Trace.balance = some (.excess 1) := by decide
example : (run 0).toOption.map Trace.balance = some (.shortfall 5_186_250) := by decide

example : explain (facts .missing) =
    .error .missingCreditEvidence := rfl
example : explain (facts .unverified) =
    .error .unverifiedCreditEvidence := rfl
example : explain (facts (.verified ⟨2021, 0⟩)) =
    .error (.wrongCreditYear 2022 2021) := rfl
example : explain
    { facts (.verified ⟨2023, 0⟩) with taxYear := some 2023 } =
    .error (.schedule .unsupportedTaxYear) := rfl
example : explain
    { facts (.verified ⟨2022, 0⟩) with scope := some .outsideModel } =
    .error (.schedule .unsupportedScope) := rfl
example : explain
    { facts (.verified ⟨2022, 0⟩) with pkp := none } =
    .error (.schedule .missingPKP) := rfl

end HukumID.Tax.PPhAnnualBalance.Tests
