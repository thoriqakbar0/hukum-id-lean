import HukumID.Tax.PPNBalance

namespace HukumID.Tax.PPNBalance.Tests

private def mayExample : Facts := ⟨may, ⟨2_000_000⟩, .verified (.eligible 4_500_000)⟩
private def juneExample : Facts := ⟨june, ⟨3_000_000⟩, .verified (.eligible 2_000_000)⟩

private def amounts (rows : List Trace) : List (Nat × Nat × Nat × Nat) :=
  rows.map fun t => (t.opening, creditable t.inputs, remittance t, carryForward t)

-- Penjelasan Pasal 9(4), PDF pp. 50–51. June alone has a shortfall before the May credit.
example : (explain .ordinary mayExample (some juneExample)).toOption.map amounts =
    some [(0, 4_500_000, 0, 2_500_000), (2_500_000, 2_000_000, 0, 1_500_000)] := by decide
example : (explain .ordinary juneExample).toOption.map amounts =
    some [(0, 2_000_000, 1_000_000, 0)] := by decide

-- Penjelasan Pasal 9(5), PDF p. 53. Only the taxable component enters the credit.
example : (explain .ordinary ⟨may, ⟨2_500_000⟩,
    .verified (.mixed 1_500_000 300_000 500_000)⟩).toOption.map amounts =
    some [(0, 1_500_000, 1_000_000, 0)] := by decide

private def atBoundary (output : Nat) :=
  (explain .ordinary mayExample (some { juneExample with output := ⟨output⟩ })).toOption.map amounts

example : atBoundary 4_499_999 =
    some [(0, 4_500_000, 0, 2_500_000), (2_500_000, 2_000_000, 0, 1)] := by decide
example : atBoundary 4_500_000 =
    some [(0, 4_500_000, 0, 2_500_000), (2_500_000, 2_000_000, 0, 0)] := by decide
example : atBoundary 4_500_001 =
    some [(0, 4_500_000, 0, 2_500_000), (2_500_000, 2_000_000, 1, 0)] := by decide

example : explain .other mayExample = .error .unsupportedScope := rfl
example : explain .ordinary { mayExample with period := PPN.supportedPeriod } =
    .error .unsupportedPeriod := rfl
example : explain .ordinary juneExample (some { juneExample with period := july }) =
    .error .unsupportedPeriod := rfl
example : explain .ordinary mayExample (some mayExample) = .error .nonConsecutivePeriods := rfl
example : explain .ordinary juneExample (some mayExample) = .error .nonConsecutivePeriods := rfl
example : explain .ordinary { mayExample with inputs := .missing } = .error .missingInputs := rfl
example : explain .ordinary mayExample (some { juneExample with inputs := .unverified }) =
    .error .unverifiedInputs := rfl
example : explain .ordinary { mayExample with inputs := .shared } = .error .allocationRequired := rfl

example : explainWith [] .ordinary mayExample none = .error .noVersion := rfl
example : explainWith [edition, edition] .ordinary mayExample none =
    .error .overlappingVersions := rfl
example : explainWith [{ edition with source := PPN.rateSource }] .ordinary mayExample none =
    .error .wrongEdition := rfl
example : explainWith [{ edition with value := [] }] .ordinary mayExample none =
    .error .wrongEdition := rfl
example : explainWith [{ edition with window := ⟨may.key, some june.key⟩ }]
    .ordinary mayExample (some juneExample) = .error .noVersion := rfl

end HukumID.Tax.PPNBalance.Tests
