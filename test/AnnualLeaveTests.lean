import HukumID.Labor.AnnualLeave

namespace AnnualLeaveTests

open HukumID
open HukumID.Labor.AnnualLeave

private def outcome (r : Except Unknown Trace) : Except Unknown (Nat × WageTreatment) :=
  r.map (fun t => (minimumWorkingDays t, wageTreatment t.leaveUse))

example : outcome (explain 2019 .ordinaryEmployee (.verified 11) .notAssessed) =
    .error .belowServiceThreshold := rfl
example : outcome (explain 2019 .ordinaryEmployee (.verified 12) .notAssessed) =
    .ok (12, .notAssessed) := rfl
example : outcome (explain 2019 .ordinaryEmployee (.verified 13) .notAssessed) =
    .ok (12, .notAssessed) := rfl
example : outcome (explain 2019 .ordinaryEmployee .unverified .notAssessed) =
    .error .unverifiedService := rfl
example : outcome (explain 2019 .unverified (.verified 12) .notAssessed) =
    .error .unverifiedScope := rfl
example : outcome (explain 2019 .other (.verified 12) .notAssessed) =
    .error .unsupportedScope := rfl
example : outcome (explain 2020 .ordinaryEmployee (.verified 12) .notAssessed) =
    .error .unsupportedYear := rfl
example : outcome (explain 2019 .ordinaryEmployee (.verified 12) .unverified) =
    .ok (12, .unknown) := rfl
example : outcome (explain 2019 .ordinaryEmployee (.verified 12) .verifiedTakenUnderRight) =
    .ok (12, .fullWage) := rfl
example : (explain 2019 .ordinaryEmployee (.verified 12) .verifiedTakenUnderRight).map (·.sourceClauses) =
    .ok [floorSource, implementationSource, wageSource] := rfl
example : (explain 2019 .ordinaryEmployee (.verified 12) .unverified).map (·.sourceClauses) =
    .ok [floorSource, implementationSource] := rfl
example : outcome (explainWith [] 2019 .ordinaryEmployee (.verified 12) .notAssessed) =
    .error .noVersion := rfl
example : outcome (explainWith [edition, edition] 2019 .ordinaryEmployee (.verified 12) .notAssessed) =
    .error .overlappingVersions := rfl
private def wrong : Version (List Citation) := { edition with value := [implementationSource] }
example : outcome (explainWith [wrong] 2019 .ordinaryEmployee (.verified 12) .notAssessed) =
    .error .wrongEdition := rfl

end AnnualLeaveTests
