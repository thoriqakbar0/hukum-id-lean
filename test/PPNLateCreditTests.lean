import HukumID.Tax.PPNLateCredit

namespace PPNLateCreditTests

open HukumID
open HukumID.Tax.PPNLateCredit
open HukumID.Tax.PPN (Period)

private def july : Period := ⟨2010, ⟨7, by decide⟩⟩
private def june : Period := ⟨2010, ⟨6, by decide⟩⟩
private def august : Period := july.next
private def september : Period := august.next
private def october : Period := september.next
private def november : Period := october.next
private def january : Period := ⟨2011, ⟨1, by decide⟩⟩
private def attested : Evidence := ⟨.confirmed, .confirmed, .confirmed⟩

private def outcome {facts : Facts} {evidence : Evidence}
    (result : Except Unknown (Trace facts evidence)) : Except Unknown Unit :=
  result.map (fun _ => ())

-- The published July invoice can use all three subsequent periods, including October.
example : outcome (explain ⟨july, august⟩ attested) = .ok () := rfl
example : outcome (explain ⟨july, september⟩ attested) = .ok () := rfl
example : outcome (explain ⟨july, october⟩ attested) = .ok () := rfl
example : outcome (explain ⟨july, november⟩ attested) = .error .beyondLaterWindow := rfl
example : outcome (explain ⟨july, july⟩ attested) = .error .notLater := rfl
example : outcome (explain ⟨july, june⟩ attested) = .error .notLater := rfl
example : outcome (explain ⟨november, january⟩ attested) = .error .unsupportedPeriod := rfl
example : outcome (explain ⟨july, october⟩ { attested with ordinaryEligibleUnclaimed := .unknown }) =
    .error (.unverified .ordinaryEligibleUnclaimed) := rfl
example : outcome (explain ⟨july, october⟩ { attested with notDeductedOrCapitalized := .contradicted }) =
    .error (.conditionNotMet .notDeductedOrCapitalized) := rfl
example : outcome (explain ⟨july, october⟩ { attested with notAudited := .unknown }) =
    .error (.unverified .notAudited) := rfl
example : outcome (explain ⟨july, october⟩ { attested with notAudited := .contradicted }) =
    .error (.conditionNotMet .notAudited) := rfl
example : outcome (explainWith [] ⟨july, october⟩ attested) = .error .noVersion := rfl
example : outcome (explainWith [edition, edition] ⟨july, october⟩ attested) =
    .error .overlappingVersions := rfl

private def overlapInOctober : Version Unit :=
  { edition with window := ⟨october.key, some november.key⟩ }
example : outcome (explainWith [edition, overlapInOctober] ⟨july, october⟩ attested) =
    .error .overlappingVersions := rfl
example : outcome (explainWith [overlapInOctober] ⟨july, october⟩ attested) =
    .error .noVersion := rfl

private def wrong : Version Unit := { edition with source := explanationSource }
example : outcome (explainWith [wrong] ⟨july, october⟩ attested) = .error .wrongEdition := rfl

example : ((explain ⟨july, october⟩ attested).map (·.sourceClauses)) =
    .ok [ruleSource, explanationSource, exampleSource, HukumID.Tax.PPN.commencementSource] := rfl

end PPNLateCreditTests
