# Historical 2022 PPh Annual Balance in Legalese L4

This executable Legalese L4 model mirrors the Lean slice introduced in
[PR #14](https://github.com/thoriqakbar0/hukum-id-lean/pull/14). It covers
ordinary full-year domestic individuals in Indonesia for tax year 2022. The
caller supplies already-determined PKP and attests to the eligibility, tax year,
and total of credits. Amounts are nonnegative whole rupiah. The rule reports
exact balance, shortfall, excess credits, invalid numeric facts, or a typed
reason for abstention.

## Run Locally

From the repository root on Linux x86-64, with Bash, curl, unzip and sha256sum:

```sh
bash l4/setup.sh
l4/.toolchain/l4 run l4/example.l4
```

The [official build 114 release](https://github.com/legalese/l4-ide/releases/tag/l4-ide-build-114)
reports version `1.6.114 (main, c0e7291, 2026-12-09)` from upstream commit
[`c0e72917f4db1bcbec533cdad3e029bf72c63977`](https://github.com/legalese/l4-ide/commit/c0e72917f4db1bcbec533cdad3e029bf72c63977).
The setup script pins the VSIX SHA-256 from GitHub's release metadata and
checks the extracted CLI's SHA-256. It caches the executable in
`l4/.toolchain/`. See the [upstream CLI guide at that commit](https://github.com/legalese/l4-ide/blob/c0e72917f4db1bcbec533cdad3e029bf72c63977/doc/tutorials/getting-started/l4-cli.md).

The example replays DJP's [*Konsultan, Contoh 1*](https://pajak.go.id/index.php/en/node/37829)
with Rp74,575,000 PKP and Rp2,148,000 verified credits:

```text
Determined OF 74575000, 5186250, (Shortfall OF 3038250)
```

The three fields are rounded PKP, scheduled tax, and balance. To try other
facts, copy [example.l4](example.l4) alongside the original and edit its
`exampleFacts` record. Its four inputs are optional tax year, optional taxpayer scope,
optional PKP, and credit evidence. Use `NOTHING` for an absent fact and
`MissingCredits`, `UnverifiedCredits`, or `VerifiedCredits year total` for evidence.
[L4 evaluates the result as a value](https://github.com/legalese/l4-ide/blob/c0e72917f4db1bcbec533cdad3e029bf72c63977/doc/tutorials/getting-started/l4-cli.md#step-3-l4-run--evaluate-a-file),
including `Unknown` and `Invalid`.

## Verify Parity

With Python 3.10+ and the repository's Lean toolchain on PATH:

```sh
python3 l4/check_parity.py
bash scripts/check.sh
```

The [fixture table](fixtures.json) compares actual `l4 run --json` values with
the Lean CLI's exit status, amounts and abstentions. Missing year, missing or
unsupported scope, and missing PKP run through Lean's public `explain` function
because the CLI requires year and PKP arguments and assumes ordinary scope.
Lean rejects negative and fractional inputs at parsing. L4 accepts typed
numbers and returns `Invalid` for those values when their guard is reached.
The checker changes the shortfall comparator in a temporary copy and verifies
that the still-executable mutant misclassifies equality and fails parity.

## Sources and Scope

[Schedule](pph17.l4) implements UU PPh Pasal 17(1)(a) and (4) as amended by UU
7/2021. [Annual balance](pph_annual_balance.l4) applies the same-year evidence
guard and comparison from Pasal 28(1), 28A and 29. The [Lean source notes](../docs/pph-annual-balance.md)
pin the official editions, provisions, page numbers, digests and the DJP example.
Parity covers the listed cases. Lean's proofs apply to its own definitions.

PKP derivation, credit eligibility, other years or regimes, current tax
guidance, refunds and filing are outside this historical slice.
