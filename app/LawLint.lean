import HukumID.Legislation.ReferenceLint
open HukumID.Legislation.ReferenceLint

def main : IO Unit := do
  IO.println s!"{realReference.source.instrument} {realReference.source.provision} -> {realReference.target}"
  IO.println s!"Source: {realReference.source.officialUrl}"
  IO.println s!"Original 2011 snapshot: {repr (classify originalSnapshot pilotScope realReference)}"
  IO.println s!"Synthetic deletion (not real law): {repr (classify simulatedDraft pilotScope realReference)}"
