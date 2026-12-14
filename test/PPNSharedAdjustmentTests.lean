import HukumID.Tax.PPNSharedAdjustment

namespace PPNSharedAdjustmentTests

open HukumID
open HukumID.Tax.PPNSharedAdjustment
open HukumID.Tax.PPN (Period)

private def march : Period := ⟨2012, ⟨3, by decide⟩⟩
private def january : Period := ⟨2012, ⟨1, by decide⟩⟩
private def exampleFacts : Facts := ⟨20000000, 14000000, ⟨60000000000, 100000000000⟩⟩

private def summary (result : Except Unknown Trace) : Except Unknown (Nat × Nat × Nat × Nat) :=
  result.map (fun t =>
    (t.priorAnnual.rupiah, t.actualAnnual.rupiah, addCredit t, reduceCredit t))

-- PMK Annex example 3: compare 14m / 4 to the actual 60% of 20m / 4, not to all of 14m.
example : summary (explain march .verifiedTruck (some exampleFacts)) =
    .ok (3500000, 3000000, 0, 500000) := rfl
example : summary (explain january .verifiedTruck (some exampleFacts)) =
    .ok (3500000, 3000000, 0, 500000) := rfl
-- Synthetic controls within the supported 2011 books fixture, not a later year's claim.
example : summary (explain march .verifiedTruck (some { exampleFacts with actual := ⟨90, 100⟩ })) =
    .ok (3500000, 4500000, 1000000, 0) := rfl
example : summary (explain march .verifiedTruck (some { exampleFacts with actual := ⟨70, 100⟩ })) =
    .ok (3500000, 3500000, 0, 0) := rfl
example : summary (explain march.next .verifiedTruck (some exampleFacts)) =
    .error .outsideFirstThreeMonths := rfl
example : summary (explain ⟨2013, march.month⟩ .verifiedTruck (some exampleFacts)) =
    .error .unsupportedPeriod := rfl
example : summary (explain march .unverified (some exampleFacts)) = .error .unverifiedScope := rfl
example : summary (explain march .outside (some exampleFacts)) = .error .unsupportedScope := rfl
example : summary (explain march .verifiedTruck none) = .error .missingFacts := rfl
example : summary (explain march .verifiedTruck (some { exampleFacts with originallyCredited := 21000000 })) =
    .error .initialCreditExceedsInput := rfl
example : summary (explain march .verifiedTruck (some { exampleFacts with originallyCredited := 14000001 })) =
    .error .fractionalRupiah := rfl
example : summary (explain march .verifiedTruck (some ⟨4, 0, ⟨1, 2⟩⟩)) =
    .error .fractionalRupiah := rfl
example : summary (explain march .verifiedTruck (some { exampleFacts with actual := ⟨0, 0⟩ })) =
    .error .zeroActualTotal := rfl
example : summary (explainWith [] march .verifiedTruck (some exampleFacts)) = .error .noVersion := rfl
example : summary (explainWith [fixtureVersion, fixtureVersion] march .verifiedTruck (some exampleFacts)) =
    .error .overlappingVersions := rfl
private def wrong : Version Unit := { fixtureVersion with source := HukumID.Tax.PPNSharedInput.pmk "Pasal 3" }
example : summary (explainWith [wrong] march .verifiedTruck (some exampleFacts)) =
    .error .wrongEdition := rfl

end PPNSharedAdjustmentTests
