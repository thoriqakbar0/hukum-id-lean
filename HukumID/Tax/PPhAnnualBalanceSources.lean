import HukumID.Source

namespace HukumID.Tax.PPhAnnualBalance

private def amendment1994 : String :=
  "https://peraturan.go.id/files/uu10-1994.pdf"

def creditSource : Citation :=
  ⟨"UU 10/1994", "Pasal I angka 31; UU PPh Pasal 28 ayat (1)", (amendment1994 ++ "#page=49")⟩

def excessSource : Citation :=
  ⟨"UU 10/1994", "Pasal I angka 32; UU PPh Pasal 28A", (amendment1994 ++ "#page=50")⟩

def shortfallSource : Citation :=
  ⟨"UU 36/2008", "Pasal I angka 22; UU PPh Pasal 29",
    "https://jdih.kemenkeu.go.id/api/download/FullText/2008/36TAHUN2008UU.htm"⟩

end HukumID.Tax.PPhAnnualBalance
