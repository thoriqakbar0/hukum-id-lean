# Lean batch ledger

One bounded rule family per batch. Use the [compilation checklist](compiling-law.md), test locally, and keep legal review separate from build status. The [instrument inventory](national-inventory.md) is a map for choosing batches, not executable coverage.

## Batch 1: historical individual PPh schedule

- **Executable scope:** full-year 2022 ordinary domestic individual rate schedule on already-determined, nonnegative annual PKP, in whole rupiah. Excludes income-to-PKP, special/final regimes, partial years, taxpayer classification, credit, withholding and amount payable.
- **Provenance:** original UU HPP [rate table](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=56), [rounding provision](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=57), and [commencement](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah#page=103). Archive SHA-256 is recorded in the [HPP manifest](../corpus/tax/hpp-2021-amendments.json). The 2022 endpoint is a software scope restriction, not a determination that the statute expired.
- **Evidence:** Lean checks monotonicity and the rounding bounds, and the trace and evaluator share the same typed bracket arithmetic. Independent fixture expectations use the source table and rounding clause. CLI checks cover a boundary just into the second bracket, source pages, and unsupported inputs.
- **Try it:** `lake exe pph17 2022 60001000` prints 5% on Rp60,000,000 and 15% on Rp1,000, giving Rp3,000,150 under this model. `lake exe pph17 2022` and `lake exe pph17 2023 0` return different unknowns, not zero.
- **Review:** no independent legal review; not a current-law or filing calculator. No unresolved legal interpretations are evaluated by this narrow endpoint.

## Next batches

1. KUP Pasal 3: turn the existing months-only annual SPT baseline and extension cap into a trace; keep calendar calculation and implementing-rule relief out until sourced.
2. Point-in-time versions: distinguish original HPP, any dated official consolidation, and later operative amendments or court holdings, starting with a narrow KUP fixture. Prove the version resolver refuses a missing or overlapping source instead of guessing.
3. Expand to other deterministic tax and deadline rules before broad judgment-dependent areas. Keep source, indexed, typed, executable, and legal-review coverage separate.
