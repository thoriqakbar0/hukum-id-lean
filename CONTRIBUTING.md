# Contributing to Hukum Indonesia Lean

A good first pull request fixes one citation, records one amendment, or adds a test to an existing rule. For a new rule family, open an issue first with the provision, applicable period, proposed scope, and one example. Check existing issues before starting.

## Set up and verify locally

Install [Elan](https://github.com/leanprover/elan) and Python 3. Elan uses the Lean version pinned in [`lean-toolchain`](lean-toolchain). Fork the repository, clone your fork, and create a topic branch. From the repository root, run:

```sh
bash scripts/check.sh
```

If you change a rule mirrored in [Legalese L4](l4/README.md) or change the mirror itself, follow the L4 setup instructions and also run `python3 l4/check_parity.py`. The main check does not run L4 parity. Keep routine checks local; do not manually start GitHub Actions for a routine PR.

## What to include

| Change | What reviewers need |
| --- | --- |
| Citation or inventory entry | The official instrument, exact provision, page, and snapshot checked. Distinguish a missing target from one outside the snapshot. |
| Amendment or court decision | The previous wording, the change, and its effective date or time at the precision supported by the source. Keep enactments and rulings separately traceable. |
| Executable rule | The applicable period and population, required facts, units, modeled exceptions, and exact clauses used. Use a typed abstention for missing evidence, unsupported cases, or unresolved readings. Do not substitute zero or silently pick a version. |

Record the SHA-256 for a new source snapshot. If official copies disagree, document the difference and justify the source you use. Check redistribution terms before adding source files. Use synthetic or public worked examples; never commit credentials, taxpayer records, or other private data.

Derive expected results from the source, not the evaluator. Test just below, at, and just above relevant cutoffs, plus a case that should abstain. For example, the historical 2022 PPh schedule takes already-determined PKP: Rp60,001,000 yields Rp3,000,150 because Rp1,000 falls in the 15% bracket. The same model should abstain for an unsupported year.

```sh
lake exe pph17 2022 60001000
lake exe pph17 2023 0  # Expected: Unknown, exit status 1
```

## Open a focused pull request

Include the source and provision, the scope and exclusions, the checks you ran and their results, and any unresolved legal reading. State whether the interpretation has been independently reviewed. A passing build verifies the model and its proofs, not the legal interpretation. If you report coverage, give a denominator and count indexed, executable, and legally reviewed work separately.

Use GitHub Issues for non-sensitive bugs and citation corrections. Include a minimal input, expected and actual results, and the relevant clause. For suspected security issues or exposed sensitive data, use GitHub’s private reporting option if available. Otherwise, ask a maintainer for a private channel without posting details publicly.

See the [compilation checklist](docs/compiling-law.md), [batch ledger](docs/lean-batches.md), and [MIT license](LICENSE). This guide follows the contributor-onboarding recommendations in [Trail of Bits’ open-sourcing guide](https://github.com/trailofbits/skills/blob/main/plugins/open-sourcing/skills/open-sourcing/SKILL.md).
