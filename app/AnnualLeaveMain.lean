import HukumID.Labor.AnnualLeave

open HukumID.Labor.AnnualLeave

private def parseScope : String → Option Scope
  | "ordinary-employee" => some .ordinaryEmployee
  | "unverified" => some .unverified
  | "other" => some .other
  | _ => none

private def parseService (text : String) : Option Service :=
  if text = "unverified" then some .unverified else text.toNat?.map Service.verified

private def parseLeave : String → Option LeaveUse
  | "taken-under-right" => some .verifiedTakenUnderRight
  | "unverified-use" => some .unverified
  | "floor-only" => some .notAssessed
  | _ => none

private def parse (args : List String) : Option (Nat × Scope × Service × LeaveUse) := do
  let [year, scope, months, use] := args | none
  return (← year.toNat?, ← parseScope scope, ← parseService months, ← parseLeave use)

private def message : Unknown → String
  | .unsupportedYear => "unsupportedYear: only the 2019 snapshot is modeled"
  | .unverifiedScope => "unverifiedScope: ordinary employment and absence of a special regime were not verified"
  | .unsupportedScope => "unsupportedScope: ordinary employment only"
  | .unverifiedService => "unverifiedService: completed continuous months were not verified"
  | .belowServiceThreshold => "belowServiceThreshold: the modeled statutory threshold has not been reached; other rights are not evaluated"
  | .noVersion => "noVersion: no source for the requested year"
  | .overlappingVersions => "overlappingVersions: source evidence is ambiguous"
  | .wrongEdition => "wrongEdition: not the pinned 2003 edition"

def main (args : List String) : IO UInt32 := do
  let some (year, scope, service, use) := parse args
    | IO.eprintln "Usage: lake exe annualleave YEAR ordinary-employee|unverified|other MONTHS|unverified floor-only|taken-under-right|unverified-use"
      return 2
  match explain year scope service use with
  | .ok trace =>
    IO.println s!"Modeled annual leave minimum: {minimumWorkingDays trace} working days"
    match wageTreatment trace.leaveUse with
    | .fullWage => IO.println "Wage treatment: full wage during verified statutory annual leave"
    | .unknown => IO.println "Wage treatment: unknown without verified statutory annual leave use"
    | .notAssessed => IO.println "Wage treatment: not assessed"
    IO.println "Historical 2019 snapshot. Not a leave balance, scheduling decision, or wage amount."
    for citation in trace.sourceClauses do
      IO.println s!"{citation.instrument}, {citation.provision}: {citation.officialUrl}"
    return 0
  | .error reason =>
    IO.eprintln s!"Unknown: {message reason}."
    return 1
