import HukumID.Tax.KUP3

open HukumID HukumID.Tax.KUP3

private def parseTaxpayer : String → Except String Taxpayer
  | "individual" => .ok .individual
  | "entity" => .ok .entity
  | _ => .error "taxpayer must be individual or entity"

private def parse : List String → Except String (Option Taxpayer × Option NoticeFacts)
  | [] => .ok (none, none)
  | [t] => (parseTaxpayer t).map (fun x => (some x, none))
  | [t, "none"] => (parseTaxpayer t).map (fun x => (some x, some .notClaimed))
  | [t, "unverified"] => (parseTaxpayer t).map (fun x => (some x, some .claimedUnverified))
  | [t, "verified", months] => do
    let k ← parseTaxpayer t
    let some n := months.toNat? | throw "extension must be whole nonnegative months"
    return (some k, some (.externallyVerified n))
  | _ => .error "usage: lake exe kup3 (individual|entity) (none|unverified|verified MONTHS)"

private def unresolved : Unknown → String
  | .missingTaxpayer => "missing taxpayer class"
  | .missingNoticeFacts => "missing extension notice facts"
  | .unverifiedNotice => "extension notice has not been independently verified"
  | .exceedsStatutoryCap => "claimed extension exceeds the two-month statutory cap"

def main (args : List String) : IO UInt32 := do
  match parse args with
  | .error e =>
    IO.eprintln e
    return 2
  | .ok (kind, notice) =>
    match explain kind notice with
    | .error e =>
      IO.eprintln s!"Unknown: {unresolved e}."
      return 1
    | .ok t =>
      IO.println "Historical KUP model under UU 28/2007; no calendar due date or filing obligation determined."
      IO.println s!"Baseline: {t.baseline} months after tax year end"
      IO.println s!"Extension used: {t.extensionMonths} months"
      IO.println s!"Modeled limit: {t.limit} months after tax year end"
      for c in [t.baselineSource, t.noticeSource] do
        IO.println s!"{c.instrument}, {c.provision}: {c.officialUrl}"
      return 0
