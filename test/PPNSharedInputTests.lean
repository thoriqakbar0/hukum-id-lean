import HukumID.Tax.PPNSharedInput

namespace PPNSharedInputTests

open HukumID
open HukumID.Tax.PPNSharedInput
open HukumID.Tax.PPN (Period)

private def fixture : Option (Nat × Forecast) := some (20000000, ⟨70, 100⟩)
private def result (run : Except Unknown Trace) : Except Unknown Nat :=
  run.map (fun trace => trace.allocation.rupiah)

example : result (explain period .verifiedShared fixture) = .ok 14000000 := rfl
example : result (explain april .verifiedShared fixture) = .ok 14000000 := rfl
example : result (explain period .verifiedShared (some (20000000, ⟨7, 10⟩))) = .ok 14000000 := rfl
example : result (explain period .verifiedShared (some (1, ⟨0, 10⟩))) = .ok 0 := rfl
example : result (explain period .verifiedShared (some (1, ⟨10, 10⟩))) = .ok 1 := rfl
example : result (explain period .verifiedShared (some (1, ⟨1, 2⟩))) = .error .fractionalRupiah := rfl
example : result (explain period .verifiedShared (some (500, ⟨0, 0⟩))) = .error .zeroForecastTotal := rfl
example : result (explain period .verifiedShared (some (0, ⟨2, 1⟩))) = .error .qualifyingExceedsTotal := rfl
example : result (explain period .verifiedShared none) = .error .missingFacts := rfl
example : result (explain period .unverified fixture) = .error .unverifiedScope := rfl
example : result (explain period .outside fixture) = .error .unsupportedScope := rfl
example : result (explain period.next .verifiedShared fixture) = .error .unsupportedPeriod := rfl
example : result (explainWith [] period .verifiedShared fixture) = .error .noVersion := rfl
example : result (explainWith [knownVersion, knownVersion] period .verifiedShared fixture) =
    .error .overlappingVersions := rfl

private def wrong : Version Unit := { knownVersion with source := pmk "Pasal 4" }
example : result (explainWith [wrong] period .verifiedShared fixture) = .error .wrongEdition := rfl

end PPNSharedInputTests
