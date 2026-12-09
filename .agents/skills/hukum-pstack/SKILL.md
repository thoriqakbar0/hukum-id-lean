---
name: hukum-pstack
description: Run the repo-local P-stack workflow for Indonesian legal corpus, Lean model, and reference-linter changes.
---

# P-stack for Hukum ID Lean

This is a small repo-local adaptation of [Thoriq’s Poteto Mode](https://github.com/thoriqakbar0/skills/blob/4b730c531f49b9b1dcfcb7ca48ba154ee1efee6e/plugins/poteto-mode/README.md), not an installation of its hooks or model routing.

1. **Sharpen.** Name the observable outcome, the legal snapshot, and the exclusions. Pick one provision, reference, or proof that demonstrates the change.
2. **Shape.** Trace the entry point. Decide on the smallest data representation that can express both a positive result and an unknown or conflicting result. If uncertain, run a tiny fixture before designing new infrastructure.
3. **Build the lever.** For repeated ingestion or review, build a reusable check rather than repeating the same manual work. Keep official text, generated facts, assumptions, and legal review status distinct.
4. **Prove it works.** Run the commands in AGENTS.md that apply. Demonstrate the result at the public Lean or CLI entry point; make one plausible broken case fail when the risk warrants it. Say what was not verified and don’t turn test counts into coverage claims.
5. **Keep it reviewable.** Keep only changes that earn their place. Record source, date, scope, behavior, and evidence in the draft PR. For user-visible changes, keep an Unreleased changelog entry. Do not run independent review or shipping playbooks unless separately requested and authorized.

If Poteto Mode is already installed in the user’s Codex session, this playbook can be used alongside it. Upstream installation is optional and changes the Codex client, not this repository. The pinned source README documents that setup.
