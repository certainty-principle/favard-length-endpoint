#!/usr/bin/env python3
"""Recheck exported theorems from an already-built project with Lean and Nanoda.

Run with 'lake env python3 tools/CheckExport.py' from the project root.
No network access or third-party Python packages are required.
"""

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

THEOREMS = [
    "Favard.Endpoint.four_corner_log26",
    "Favard.Endpoint.manuscript_log26",
    "Favard.Endpoint.favard_log26",
    "Favard.Endpoint.manuscript_log2589",
    "Favard.Endpoint.favard_log2589",
    "Favard.Endpoint.manuscript_epsilon",
    "Favard.Endpoint.favard_epsilon",
    "Favard.Endpoint.directional_tail_real",
    "Favard.Endpoint.projection_integrable",
    "Favard.Endpoint.stage_projection_compact",
    "Favard.Endpoint.stage_projection_finite",
    "Favard.Endpoint.stage_projection_lower",
    "Favard.Endpoint.stage_angular",
    "Favard.Endpoint.manuscriptFavard_pos",
    "FourCorner.log26",
    "FourCorner.little_o",
    "FourCorner.ratio_tends_to_zero",
]
PERMITTED = {"propext", "Classical.choice", "Quot.sound"}


def report(*args, **options):
    print(*args, flush=True, **options)


def inspect_export(path):
    """Resolve the names of exported theorems and axioms, streaming the data."""
    names = {0: ""}
    found, axioms = set(), set()
    digest = hashlib.sha256()
    count = 0
    with path.open("rb") as stream:
        for line in stream:
            digest.update(line)
            if b'"in":' not in line and b'"axiom":' not in line and b'"thm":' not in line:
                continue
            item = json.loads(line)
            if "in" in item:
                part = item["str"] if "str" in item else item["num"]
                parent = names[part["pre"]]
                component = part["str"] if "str" in part else str(part["i"])
                names[item["in"]] = parent + "." + component if parent else component
            elif "thm" in item:
                count += 1
                name = names[item["thm"]["name"]]
                if name in THEOREMS:
                    found.add(name)
            elif "axiom" in item:
                axioms.add(names[item["axiom"]["name"]])
    report("Export SHA-256", digest.hexdigest())
    report("Exported theorem declarations including dependencies", count)
    report("Axiom declarations", ", ".join(sorted(axioms)))
    if found != set(THEOREMS):
        raise ValueError("Missing theorem declarations " + repr(set(THEOREMS) - found))
    if axioms != PERMITTED:
        raise ValueError("Unexpected axiom list " + repr(axioms))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--save", type=Path, help="Save the checked export to a new file")
    options = parser.parse_args()
    prefix = Path(subprocess.check_output(["lean", "--print-prefix"], text=True).strip())
    suffix = ".exe" if os.name == "nt" else ""
    tools = {name: prefix / "bin" / (name + suffix)
             for name in ("leanexport", "leanchecker", "nanoda_bin")}
    for tool in tools.values():
        if not tool.is_file():
            raise FileNotFoundError(tool)
    report(subprocess.check_output(["lean", "--version"], text=True).strip())
    report("Checking", *THEOREMS, sep="\n  ")
    with tempfile.TemporaryDirectory(prefix="favard-export-") as tmp:
        # Build the supplementary theorems without writing into Lake's build tree.
        report("Compiling LogN.lean")
        subprocess.run(["lean", "-DwarningAsError=true", "-o", Path(tmp) / "LogN.olean",
                        "LogN.lean"], check=True)
        env = dict(os.environ)
        env["LEAN_PATH"] = tmp + os.pathsep + env.get("LEAN_PATH", "")
        path = Path(tmp) / "endpoint.ndjson"
        with path.open("wb") as stream:
            subprocess.run([tools["leanexport"], "LogN", "--", *THEOREMS], env=env,
                           stdout=stream, check=True)
        inspect_export(path)
        cfg = Path(tmp) / "nanoda.json"
        cfg.write_text(json.dumps({
            "use_stdin": False,
            "export_file_path": str(path),
            "permitted_axioms": sorted(PERMITTED),
            "unpermitted_axiom_hard_error": True,
            "num_threads": 2,
            "nat_extension": True,
            "string_extension": True,
        }))
        for name, args in [("nanoda_bin", [cfg]), ("leanchecker", ["--from-export", path])]:
            report("Running", name)
            subprocess.run([tools[name], *args], check=True)
            report(name, "accepted the export")
        if options.save is not None:
            with path.open("rb") as src, options.save.open("xb") as dest:
                shutil.copyfileobj(src, dest)


if __name__ == "__main__":
    main()

