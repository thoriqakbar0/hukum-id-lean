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
