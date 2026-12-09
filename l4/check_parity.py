#!/usr/bin/env python3
"""Replay shared fixtures through Legalese L4 and the public Lean entry points."""

import json
import re
import shutil
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
L4 = HERE / ".toolchain/l4"
ORDINARY = "OrdinaryDomesticIndividualFullYear"
MODEL_REASONS = {
    "MissingTaxYear": "missingTaxYear",
    "MissingScope": "missingScope",
    "UnsupportedScope": "unsupportedScope",
    "MissingPkp": "missingPKP",
}
CLI_REASONS = {
    "missing eligible credit evidence": "MissingCreditEvidence",
    "eligible credit evidence is unverified": "UnverifiedCreditEvidence",
    "tax year outside this model (2022 only)": "UnsupportedTaxYear",
}


def run(command):
    return subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=120)


def require_success(process):
    if process.returncode:
        raise RuntimeError(process.stdout + process.stderr)
    return process.stdout


def lean_cli(args):
    process = run(["lake", "exe", "pphbalance", *args])
    stdout, stderr = process.stdout, process.stderr
    if process.returncode == 0:
        rounded = re.search(r"^Rounded PKP: Rp([0-9]+)$", stdout, re.M)
        tax = re.search(r"^Modeled schedule total: Rp([0-9]+)$", stdout, re.M)
        balance = re.search(
            r"^(Exact balance|Shortfall \(Pasal 29\)|Excess credits \(Pasal 28A\)): Rp([0-9]+)$",
            stdout, re.M,
        )
        if rounded and tax and balance:
            label, amount = balance.groups()
            if label == "Exact balance" and amount == "0":
                outcome = "Exact"
            elif label.startswith("Shortfall"):
                outcome = f"(Shortfall OF {amount})"
            elif label.startswith("Excess"):
                outcome = f"(Excess OF {amount})"
            else:
                raise RuntimeError(f"Unexpected Lean balance: {balance[0]}")
            return f"Determined OF {rounded[1]}, {tax[1]}, {outcome}"
    elif process.returncode == 1:
        for message, reason in CLI_REASONS.items():
            if f"Unknown: {message}." in stderr.splitlines():
                return f"Unknown OF {reason}"
        wrong_year = re.search(
            r"^Unknown: credit tax year ([0-9]+) differs from balance tax year 2022\.$",
            stderr, re.M,
        )
        if wrong_year:
            return f"Unknown OF (WrongCreditYear OF {wrong_year[1]})"
    elif process.returncode == 2 and stderr.startswith("Usage: lake exe pphbalance "):
        return "Invalid"
    raise RuntimeError(f"Unexpected Lean result ({process.returncode}):\n{stdout}{stderr}")


def l4_call(year, scope, pkp, credits):
    def maybe(value):
        return "NOTHING" if value is None else f"(JUST OF ({value}))"

    return f"#EVAL annualBalance (Facts {maybe(year)} {maybe(scope)} {maybe(pkp)} {credits})"


def cli_directive(args):
    year, pkp, *evidence = args
    if not evidence:
        credits = "MissingCredits"
    elif evidence == ["unverified"]:
        credits = "UnverifiedCredits"
    else:
        _, credit_year, total = evidence
        credits = f"(VerifiedCredits ({credit_year}) ({total}))"
    return l4_call(year, ORDINARY, pkp, credits)


def lean_model_checks(directory, fixtures):
    # Scope and missing year/PKP cannot be supplied to the Lean CLI.
    probe = directory / "ModelParity.lean"
    declarations = ["import HukumID.Tax.PPhAnnualBalance", "open HukumID.Tax.PPhAnnualBalance"]
    scopes = {None: "none", ORDINARY: "some .ordinaryDomesticIndividualFullYear",
              "OutsideModel": "some .outsideModel"}
    for fixture in fixtures:
        year = "none" if fixture["year"] is None else f"some {fixture['year']}"
        pkp = "none" if fixture["pkp"] is None else f"some ⟨{fixture['pkp']}⟩"
        scope = scopes[fixture["scope"]]
        reason = MODEL_REASONS[fixture["expected"]]
        declarations.append(
            f'\n-- {fixture["name"]}\n'
            f"example : (match explain ⟨{year}, {scope}, {pkp}, .missing⟩ with\n"
            f"  | .ok _ => none\n"
            f"  | .error reason => some reason) = some (.schedule .{reason}) := rfl"
        )
    probe.write_text("\n".join(declarations) + "\n", encoding="utf-8")
    require_success(run(["lake", "env", "lean", str(probe)]))


def evaluate(directory, directives):
    entry = directory / "parity.l4"
    entry.write_text("IMPORT pph_annual_balance\n\n" + "\n".join(directives) + "\n")
    result = json.loads(require_success(run([str(L4), "run", str(entry), "--json"])))
    values = result["results"]
    if not result["ok"] or len(values) != len(directives) or any(
        value["kind"] != "value" for value in values
    ):
        raise RuntimeError(f"Unexpected L4 evaluation: {result}")
    return [value["value"] for value in values]


def compare(engine, names, expected, actual):
    for name, want, got in zip(names, expected, actual, strict=True):
        if got != want:
            raise ValueError(f"{engine} / {name}: expected {want}, got {got}")


def main():
    fixtures = json.loads((HERE / "fixtures.json").read_text())
    cli = fixtures["cli"]
    model = fixtures["model"]
    names = [case["name"] for case in cli + model]
    cli_expected = [case["expected"] for case in cli]
    expected = cli_expected + [f'Unknown OF {case["expected"]}' for case in model]
    directives = [cli_directive(case["args"]) for case in cli]
    directives.extend(
        l4_call(case["year"], case["scope"], case["pkp"], "MissingCredits")
        for case in model
    )
    require_success(run(["lake", "build", "pphbalance"]))
    compare("Lean CLI", names[:len(cli)], cli_expected, [lean_cli(case["args"]) for case in cli])
    with TemporaryDirectory(prefix="hukum-l4-") as tmp:
        directory = Path(tmp)
        lean_model_checks(directory, model)
        for module in ("pph17.l4", "pph_annual_balance.l4"):
            shutil.copyfile(HERE / module, directory / module)
        compare("L4", names, expected, evaluate(directory, directives))
        print(f"Parity passed for {len(cli)} Lean CLI cases and {len(model)} Lean model guards.")

        rule = directory / "pph_annual_balance.l4"
        source = rule.read_text()
        original = "IF tax > credits THEN Shortfall"
        if source.count(original) != 1:
            raise RuntimeError("Could not locate the shortfall comparator for the mutation check")
        rule.write_text(source.replace(original, "IF tax >= credits THEN Shortfall"))
        mutated = evaluate(directory, directives)
        try:
            compare("mutated L4", names, expected, mutated)
        except ValueError as mismatch:
            if mutated[names.index("exact positive")] != "Determined OF 74575000, 5186250, (Shortfall OF 0)":
                raise RuntimeError("Mutation did not exercise equality as intended") from mismatch
            print(f"Mutation rejected: {mismatch}")
        else:
            raise RuntimeError("Parity accepted the parity-breaking comparator")


if __name__ == "__main__":
    main()
