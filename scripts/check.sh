#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
python3 scripts/gen_tax_index.py --check
python3 scripts/check_corpus.py
python3 test/test_ocr_law.py
python3 scripts/national_index.py
python3 scripts/catalog_inventory.py
lawcodex_example="$(python3 scripts/lawcodex_index.py --find UU 7 2021 --pasal 43A)"
grep -Fq '#L552' <<<"$lawcodex_example"
grep -Fq '#L3042' <<<"$lawcodex_example"
lake build
lake exe lawlint
trace="$(lake exe pph17 2022 60001000)"
grep -Fxq 'Modeled schedule total: Rp3000150' <<<"$trace"
grep -Fxq '15%: Rp1000 -> Rp150' <<<"$trace"
grep -Fq 'naskah#page=56' <<<"$trace"
grep -Fq 'naskah#page=57' <<<"$trace"
grep -Fq 'naskah#page=103' <<<"$trace"
assert_unknown() {
  local expected="$1" output status=0
  shift
  output="$(lake exe pph17 "$@" 2>&1)" || status=$?
  [[ "$status" = 1 ]]
  grep -Fxq "$expected" <<<"$output"
}
assert_unknown 'Unknown: missing already-determined taxable income (PKP).' 2022
assert_unknown 'Unknown: tax year not covered by this model (only 2022).' 2023 0

kup_trace="$(lake exe kup3 entity verified 2)"
grep -Fxq 'Modeled limit: 6 months after tax year end' <<<"$kup_trace"
grep -Fq 'ayat (3) huruf c' <<<"$kup_trace"
grep -Fq '#page=11' <<<"$kup_trace"
kup_unknown() {
  local expected="$1" output status=0
  shift
  output="$(lake exe kup3 "$@" 2>&1)" || status=$?
  [[ "$status" = 1 ]]
  grep -Fxq "$expected" <<<"$output"
}
kup_unknown 'Unknown: extension notice has not been independently verified.' entity unverified
kup_unknown 'Unknown: claimed extension exceeds the two-month statutory cap.' entity verified 3

balance_trace="$(lake exe pphbalance 2022 74575000 verified 2022 2148000)"
grep -Fxq 'Historical annual PPh balance, tax year 2022' <<<"$balance_trace"
grep -Fxq '15%: Rp14575000 -> Rp2186250' <<<"$balance_trace"
grep -Fxq 'Modeled schedule total: Rp5186250' <<<"$balance_trace"
grep -Fxq 'Attested eligible credits for 2022: Rp2148000' <<<"$balance_trace"
grep -Fxq 'Shortfall (Pasal 29): Rp3038250' <<<"$balance_trace"
grep -Fq 'Schedule: UU PPh as amended by UU 7/2021, UU HPP Pasal 3 angka 7' <<<"$balance_trace"
grep -Fq 'Credits: UU 10/1994, Pasal I angka 31; UU PPh Pasal 28 ayat (1)' <<<"$balance_trace"
grep -Fq 'uu10-1994.pdf#page=49' <<<"$balance_trace"
grep -Fq 'Outcome comparison: UU 36/2008, Pasal I angka 22; UU PPh Pasal 29' <<<"$balance_trace"

balance_exact="$(lake exe pphbalance 2022 0 verified 2022 0)"
grep -Fxq 'Exact balance: Rp0' <<<"$balance_exact"
grep -Fq 'UU PPh Pasal 28A' <<<"$balance_exact"
grep -Fq 'UU PPh Pasal 29' <<<"$balance_exact"

balance_excess="$(lake exe pphbalance 2022 74575000 verified 2022 5186251)"
grep -Fxq 'Excess credits (Pasal 28A): Rp1' <<<"$balance_excess"
grep -Fq 'Outcome comparison: UU 10/1994, Pasal I angka 32; UU PPh Pasal 28A' <<<"$balance_excess"
grep -Fq 'uu10-1994.pdf#page=50' <<<"$balance_excess"

balance_error() {
  local expected_status="$1" expected="$2" output status=0
  shift 2
  output="$(lake exe pphbalance "$@" 2>&1)" || status=$?
  [[ "$status" = "$expected_status" ]]
  grep -Fq "$expected" <<<"$output"
}
balance_error 1 'Unknown: missing eligible credit evidence.' 2022 0
balance_error 1 'Unknown: eligible credit evidence is unverified.' 2022 0 unverified
balance_error 1 'Unknown: credit tax year 2021 differs from balance tax year 2022.' 2022 0 verified 2021 0
balance_error 1 'Unknown: tax year outside this model (2022 only).' 2023 0 verified 2023 0
balance_error 2 'Usage: lake exe pphbalance' 2022 0 verified 2022 -1

kup_date="$(lake exe kup3date 2022-12-31 verified 2023-04-30 2023-05-15)"
grep -Fxq 'Baseline deadline: 2023-04-30 (expiry 24:00 WIB)' <<<"$kup_date"
grep -Fxq 'Modeled deadline: 2023-05-15' <<<"$kup_date"
grep -Fq 'PER-21/PJ/2009' <<<"$kup_date"
grep -Fq '243~PMK.03~2014Per.htm' <<<"$kup_date"
grep -Fq 'Pasal 16A(1)' <<<"$kup_date"
grep -Fq 'SP-17' <<<"$kup_date"
kup_date_cap="$(lake exe kup3date 2022-12-31 verified 2023-01-01 2023-06-30)"
grep -Fxq 'Modeled deadline: 2023-06-30' <<<"$kup_date_cap"
kup_date_none="$(lake exe kup3date 2022-12-31 none)"
grep -Fxq 'Modeled deadline: 2023-04-30' <<<"$kup_date_none"
kup_date_error() {
  local expected_status="$1" expected="$2" output status=0
  shift 2
  output="$(lake exe kup3date "$@" 2>&1)" || status=$?
  [[ "$status" = "$expected_status" ]]
  grep -Fq "$expected" <<<"$output"
}
kup_date_error 1 'missing extension notice facts' 2022-12-31
kup_date_error 1 'not been independently verified' 2022-12-31 unverified
kup_date_error 1 'missing calendar coverage' 2023-12-31 none
kup_date_error 1 'must be after year-end' 2022-12-31 verified 2022-12-31 2023-06-30
kup_date_error 1 'after 2023-04-30' 2022-12-31 verified 2023-05-01 2023-06-30
kup_date_error 1 'through-date must be after' 2022-12-31 verified 2023-04-30 2023-04-30
kup_date_error 1 'exceeds 2023-06-30' 2022-12-31 verified 2023-04-30 2023-07-01
kup_date_error 2 'Invalid canonical Gregorian date' 2022-12-31 verified 2023-02-29 2023-06-30
kup_date_error 2 'Invalid canonical Gregorian date' 2022-12-31 verified 2023-4-30 2023-06-30
kup_date_error 2 'Usage:' 2022-12-31 verified 2023-04-30
kup_date_error 2 'Invalid canonical Gregorian date' 2022-12-31 verified 2023-13-01 2023-06-30
kup_date_error 1 'missing calendar coverage' 2024-02-29 none

# UU 42/2009, Penjelasan Pasal 8A(1), example (a).
ppn_example="$(lake exe ppn 2010-04 ordinary 25000000)"
grep -Fxq 'Output PPN: Rp2500000' <<<"$ppn_example"
grep -Fxq 'Rate: 10%' <<<"$ppn_example"
grep -Fq '#page=48' <<<"$ppn_example"
grep -Fq '#page=12' <<<"$ppn_example"
grep -Fq '#page=13' <<<"$ppn_example"

for pair in "0 0" "10 1"; do
  read -r base tax <<<"$pair"
  trace="$(lake exe ppn 2010-04 ordinary "$base")"
  grep -Fxq "Output PPN: Rp$tax" <<<"$trace"
done

ppn_error() {
  local expected_status="$1" reason="$2" output status=0
  shift 2
  output="$(lake exe ppn "$@" 2>&1)" || status=$?
  [[ "$status" = "$expected_status" ]]
  grep -Fq "$reason" <<<"$output"
}
ppn_error 1 missingPeriod
ppn_error 1 unsupportedPeriod 2010-03 ordinary 25000000
ppn_error 1 unsupportedPeriod 2010-05 ordinary 25000000
ppn_error 1 missingRegime 2010-04
ppn_error 1 unsupportedRegime 2010-04 other 25000000
ppn_error 1 missingBase 2010-04 ordinary
ppn_error 1 fractionalRupiah 2010-04 ordinary 9
ppn_error 1 fractionalRupiah 2010-04 ordinary 11
ppn_error 2 'Invalid input' 2010-13 ordinary 25000000
ppn_error 2 'Invalid input' 2010-04 ordinary -10

# UU 42/2009, Penjelasan Pasal 9(4) and (5), PDF pp. 50–51 and 53.
ppn_months="$(lake exe ppnbalance ordinary 2010-05 2000000 verified 4500000 next 2010-06 3000000 verified 2000000)"
grep -Fxq 'Carry to 2010-06: Rp2500000' <<<"$ppn_months"
grep -Fxq 'Opening carry: Rp2500000' <<<"$ppn_months"
grep -Fxq 'Carry to 2010-07: Rp1500000' <<<"$ppn_months"
grep -Fq '#page=13' <<<"$ppn_months"
grep -Fq '#page=14' <<<"$ppn_months"
grep -Fq '#page=50' <<<"$ppn_months"
grep -Fq '#page=51' <<<"$ppn_months"

ppn_mixed="$(lake exe ppnbalance ordinary 2010-05 2500000 mixed 1500000 300000 500000)"
grep -Fxq 'Creditable input PPN: Rp1500000' <<<"$ppn_mixed"
grep -Fxq 'PPN to remit: Rp1000000' <<<"$ppn_mixed"
grep -Fq '#page=15' <<<"$ppn_mixed"
grep -Fq '#page=53' <<<"$ppn_mixed"

for triple in "9 1 0" "10 0 0" "11 0 1"; do
  read -r credit remit carry <<<"$triple"
  trace="$(lake exe ppnbalance ordinary 2010-05 10 verified "$credit")"
  grep -Fxq "PPN to remit: Rp$remit" <<<"$trace"
  grep -Fxq "Carry to 2010-06: Rp$carry" <<<"$trace"
done

ppn_balance_error() {
  local expected_status="$1" reason="$2" output status=0
  shift 2
  output="$(lake exe ppnbalance "$@" 2>&1)" || status=$?
  [[ "$status" = "$expected_status" ]]
  grep -Fq "$reason" <<<"$output"
}
ppn_balance_error 1 'outside the ordinary' other 2010-05 0 verified 0
ppn_balance_error 1 'only May and June' ordinary 2010-04 0 verified 0
ppn_balance_error 1 'only May and June' ordinary 2010-07 0 verified 0
ppn_balance_error 1 'missing input tax' ordinary 2010-05 0
ppn_balance_error 1 'not been verified' ordinary 2010-05 0 verified 0 next 2010-06 0 unverified
ppn_balance_error 1 'Pasal 9(6)' ordinary 2010-05 3500000 shared
ppn_balance_error 1 'immediately follow' ordinary 2010-05 0 verified 0 next 2010-05 0 verified 0
ppn_balance_error 2 'Usage:' ordinary 2010-05 0 verified -1
ppn_balance_error 2 'Usage:' ordinary 2010-5 0 verified 0
ppn_balance_error 2 'Usage:' ordinary 2010-05 0 mixed 100 20
ppn_balance_error 2 'Usage:' ordinary 2010-05 0 verified 0 next

late_credit="$(lake exe ppnlate 2010-07 2010-10 yes yes yes)"
grep -Fxq 'Later-period route supported: 2010-07 → 2010-10' <<<"$late_credit"
for page in 18 24 58 59; do
  grep -Fq "#page=$page" <<<"$late_credit"
done

ppn_late_error() {
  local expected_status="$1" reason="$2" output status=0
  shift 2
  output="$(lake exe ppnlate "$@" 2>&1)" || status=$?
  [[ "$status" = "$expected_status" ]]
  grep -Fq "$reason" <<<"$output"
}

ppn_late_error 1 'beyondLaterWindow' 2010-07 2010-11 yes yes yes
ppn_late_error 1 'notLater' 2010-07 2010-07 yes yes yes
ppn_late_error 1 'unverified: no audit' 2010-07 2010-10 yes yes unknown
ppn_late_error 1 'conditionNotMet: input PPN not deducted or capitalized' 2010-07 2010-10 yes no yes
ppn_late_error 1 'unsupportedPeriod' 2010-11 2011-01 yes yes yes
ppn_late_error 2 'Usage:' 2010-07 2010-10 yes yes

shared_input="$(lake exe ppnshared 2011-02 verified-shared 20000000 70 100)"
grep -Fxq 'Provisional shared input PPN credit: Rp14000000' <<<"$shared_input"
grep -Fxq 'Forecast share: 70/100' <<<"$shared_input"
grep -Fq 'PMK 78/PMK.03/2010, Pasal 3:' <<<"$shared_input"

ppn_shared_error() {
  local expected_status="$1" reason="$2" output status=0
  shift 2
  output="$(lake exe ppnshared "$@" 2>&1)" || status=$?
  [[ "$status" = "$expected_status" ]]
  grep -Fq "$reason" <<<"$output"
}

ppn_shared_error 1 'missingFacts' 2011-02 verified-shared
ppn_shared_error 1 'unverifiedScope' 2011-02 unverified 20000000 70 100
ppn_shared_error 1 'fractionalRupiah' 2011-02 verified-shared 1 1 2
ppn_shared_error 1 'zeroForecastTotal' 2011-02 verified-shared 1 0 0
ppn_shared_error 1 'qualifyingExceedsTotal' 2011-02 verified-shared 0 2 1
ppn_shared_error 1 'unsupportedPeriod' 2014-02 verified-shared 20000000 70 100
ppn_shared_error 2 'Usage:' 2011-02 verified-shared -1 70 100

adjustment="$(lake exe ppnsharedadjust 2012-03 verified-truck 20000000 14000000 60000000000 100000000000)"
grep -Fxq 'Previously credited annual portion: Rp3500000' <<<"$adjustment"
grep -Fxq 'Recalculated annual input PPN: Rp3000000' <<<"$adjustment"
grep -Fxq 'Add credit: Rp0' <<<"$adjustment"
grep -Fxq 'Reduce credit: Rp500000' <<<"$adjustment"
grep -Fq 'PMK 78/PMK.03/2010, Pasal 5:' <<<"$adjustment"

ppn_adjustment_error() {
  local expected_status="$1" reason="$2" output status=0
  shift 2
  output="$(lake exe ppnsharedadjust "$@" 2>&1)" || status=$?
  [[ "$status" = "$expected_status" ]]
  grep -Fq "$reason" <<<"$output"
}

ppn_adjustment_error 1 'outsideFirstThreeMonths' 2012-04 verified-truck 20000000 14000000 60 100
ppn_adjustment_error 1 'initialCreditExceedsInput' 2012-03 verified-truck 20000000 21000000 60 100
ppn_adjustment_error 1 'unverifiedScope' 2012-03 unverified 20000000 14000000 60 100
ppn_adjustment_error 1 'fractionalRupiah' 2012-03 verified-truck 20000000 14000001 60 100
ppn_adjustment_error 2 'Usage:' 2012-03 verified-truck 20000000 14000000 60
