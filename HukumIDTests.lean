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
