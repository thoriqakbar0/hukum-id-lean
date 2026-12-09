import HukumID.Tax.KUP3Date

open HukumID.Tax.KUP3Date

private def usage :=
  "Usage: lake exe kup3date YEAR-END [none|unverified|verified RECEIPT-DATE THROUGH-DATE]"

private def date (text : String) : Except String Std.Time.PlainDate :=
  let invalid := s!"Invalid canonical Gregorian date: {text} (expected YYYY-MM-DD)"
  do
    let result ← (Std.Time.PlainDate.fromSQLDateString text).mapError (fun _ => invalid)
    unless text.length == 10 && result.toSQLDateString == text do throw invalid
    return result

private def parse (args : List String) :
    Except String (Std.Time.PlainDate × Option NoticeFacts) := do
  match args with
  | [endText] => return (← date endText, none)
  | [endText, "none"] => return (← date endText, some .notClaimed)
  | [endText, "unverified"] => return (← date endText, some .unverified)
  | [endText, "verified", receipt, throughDate] =>
    return (← date endText, some (.verified (← date receipt) (← date throughDate)))
  | _ => throw usage

private def unresolved : Unknown → String
  | .missingCalendarCoverage => "missing calendar coverage (only year-end 2022-12-31)"
  | .missingNoticeFacts => "missing extension notice facts"
  | .unverifiedNotice => "extension notice has not been independently verified"
  | .receiptOutsideScope => "effective WIB receipt date must be after year-end"
  | .lateNotice => "effective WIB receipt date is after 2023-04-30"
  | .throughDateNotAfterBaseline => "requested through-date must be after 2023-04-30"
  | .exceedsStatutoryCap => "requested through-date exceeds 2023-06-30 statutory cap"

def main (args : List String) : IO UInt32 := do
  match parse args with
  | .error message =>
    IO.eprintln message
    return 2
  | .ok (endDate, notice) =>
    match explain endDate notice with
    | .error reason =>
      IO.eprintln s!"Unknown: {unresolved reason}."
      return 1
    | .ok result =>
      IO.println "Historical KUP calendar model: ordinary 2022 entity; first notice; no special relief."
      IO.println s!"Tax year end: {result.endDate.toSQLDateString}"
      IO.println s!"Baseline deadline: {result.baselineDate.toSQLDateString} (expiry 24:00 WIB)"
      IO.println s!"Two-month cap: {result.capDate.toSQLDateString}"
      match result.notice with
      | .verified receipt throughDate =>
        IO.println s!"Externally verified effective receipt WIB date: {receipt.toSQLDateString}"
        IO.println s!"Date stated in the notice: {throughDate.toSQLDateString}"
      | _ => IO.println "Extension notice: not claimed"
      IO.println s!"Modeled deadline: {result.deadline.toSQLDateString}"
      for source in sources do
        IO.println s!"{source.instrument}, {source.provision}: {source.officialUrl}"
      return 0
