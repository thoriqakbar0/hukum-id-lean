#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
python3 scripts/gen_tax_index.py --check
python3 scripts/check_corpus.py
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
