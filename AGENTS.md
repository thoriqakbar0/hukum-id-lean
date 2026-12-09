# Agent instructions

Start with [README.md](README.md), [the coverage plan](docs/coverage.md), the [compilation guidelines](docs/compiling-law.md), and the [KUP version-evidence skill](.agents/skills/kup-version-evidence/SKILL.md). These instructions are adapted from [Thoriq’s AGENTS.md](https://github.com/thoriqakbar0/skills/blob/4b730c531f49b9b1dcfcb7ca48ba154ee1efee6e/AGENTS.md) for this repository.

- For nontrivial work, sharpen the brief: the real goal, what done looks like, what would make it excellent, and what to leave out. Then take the smallest verifiable step. Read the normal entry point before editing. Remove needless complexity rather than adding configuration.
- Before modeling a provision, locate the official text by instrument, article, paragraph or letter, edition, jurisdiction, and effective date. Keep source transcription, versioning, legal interpretation, and mathematical proof separate. Record ambiguity or a coverage gap rather than guessing. Do not count an indexed citation as a modeled or legally reviewed rule.
- Start with the data shape. Use explicit types for jurisdiction, dates, tax bases, unknown inputs, and missing or overlapping versions. Keep the checked core deterministic and small. Do not weaken a check, add a proof shortcut, or silently treat an unindexed reference as a drafting error.
- Verify through the normal entry point. Run `lake build` and `python3 scripts/check_corpus.py` for model or corpus changes, plus `lake exe lawlint` for reference changes. For new observable behavior, add a regression through the public model or CLI, with a negative or boundary case. Proof obligations belong alongside the model, not in place of an end-to-end check.
- Before a GitHub write, verify the intended repo, owner and branch. Keep conventional commits focused and draft PRs clear about scope, evidence, and limitations. Do not merge, deploy, force-push, change access, or release without explicit authorization. Use the machine-installed P-stack when requested; do not vendor it here or run extra review panels or hosted verification by default.

## CI budget and landing

- Run `bash scripts/check.sh` locally before landing. Keep GitHub Actions manual-only; do not trigger a hosted run without a separate request. If the checks pass and the PR is safe to merge, the owner has authorized merging this repository’s work to `main`. Verify the exact head and destination; never bypass server protections.
