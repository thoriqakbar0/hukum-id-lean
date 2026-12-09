#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
python3 scripts/gen_tax_index.py --check
python3 scripts/check_corpus.py
python3 scripts/national_index.py
python3 scripts/catalog_inventory.py
lake build
lake exe lawlint
