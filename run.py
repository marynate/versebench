"""Run a single VerseBench workload with an explicitly supplied runtime."""
from __future__ import annotations

import argparse
from decimal import Decimal
import hashlib
import json
from pathlib import Path
import re
import shutil
import statistics
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parent
REGISTRY = json.loads((ROOT / "spec/workloads.json").read_text(encoding="utf-8"))["workloads"]
IDENTITY = json.loads((ROOT / "spec/fingerprints.json").read_text(encoding="utf-8"))
PROFILES = ("verse-standalone", "verse-vm", "verse-bpvm", "gdscript", "angelscript",
            "lua54", "python", "node", "csharp", "cpp")
FUNCTIONS = dict(zip((f"B{i:02}" for i in range(9, 17)),
                     ("Fib", "Graph", "Strings", "Dispatch", "Events", "Spatial", "Behavior", "Inventory")))
EPIC = ("verse-vm", "verse-bpvm")
EXTENDED = set(FUNCTIONS)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def plan(profile, workload, scale):
    fixture = REGISTRY[workload]["scales"][scale]
    n = fixture["size"]
    group = ("kernel" if workload in ("B01", "B03", "B06") else
             "core_extra" if workload in ("B02", "B04", "B05") else "gameplay_extra")
    extended = workload in EXTENDED
    generated = None
    target = workload
    if profile.startswith("verse-"):
        source = (("extended_gameplay" if workload in ("B11", "B14", "B16") else "extended_core")
                  if extended else "probe" if group == "kernel" else group)
        rel = f"implementations/verse-clr/{source}.verse"
        if extended or profile == "verse-standalone":
            body = (ROOT / rel).read_text(encoding="utf-8")
            if extended:
                target = "BenchScale"
                body += f"\nBenchScale()<transacts>:int = {FUNCTIONS[workload]}({n})\n"
            if profile == "verse-standalone":
                body += '\nblock:\n    Print("{' + target + '()}")\n'
            # The measured Windows script bytes use CRLF, including the wrapper.
            generated = body.replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8")
        argv = ["--nolog", "--open={source}", f"--target={target}"] if profile in EPIC else ["{source}"]
    elif profile in ("cpp", "csharp"):
        rel = (f"implementations/cpp/{'extended' if extended else 'kernel'}.cpp" if profile == "cpp"
               else f"implementations/{'csharp-extended' if extended else 'csharp'}/Program.cs")
        argv = [workload, str(n)]
    elif profile in ("python", "node", "gdscript"):
        ext = {"python": "py", "node": "js", "gdscript": "gd"}[profile]
        rel = f"implementations/{profile}/{'extended' if extended else group}.{ext}"
        prefix = ["-B"] if profile == "python" else ["--headless", "--script"] if profile == "gdscript" else []
        argv = prefix + ["{source}"] + (["--"] if profile == "gdscript" else []) + [workload, "checksum" if workload == "B07" else str(n)]
    else:
        lang = "lua" if profile == "lua54" else "angelscript"
        ext = "lua" if lang == "lua" else "as"
        stem = "extended" if extended else "pathfinding" if workload == "B07" else "kernel"
        rel = f"implementations/{lang}/{stem}.{ext}"
        argv = (["-E"] if lang == "lua" else []) + ["{source}"] + (["checksum"] if workload == "B07" else [workload, str(n)])
    source_bytes = (ROOT / rel).read_bytes() if generated is None else generated
    return {"source": rel, "generated": generated, "argv": argv, "target": target,
            "checksum": fixture["checksum"], "source_sha256": digest(source_bytes)}


def verify():
    for rel, expected in IDENTITY["source_files"].items():
        assert digest((ROOT / rel).read_bytes()) == expected, rel
    routes = 0
    for wid in REGISTRY:
        for scale in REGISTRY[wid]["scales"]:
            for profile in PROFILES:
                planned = plan(profile, wid, scale)
                assert (ROOT / planned["source"]).is_file()
                routes += 1
    for measured in IDENTITY["measured"]:
        route = plan(measured["profile"], measured["workload"], "default")
        assert route["source"] == measured["source"], route["source"]
        assert route["source_sha256"] == measured["source_sha256"], route["source"]
    normalized = sum("measured_source_sha256" in m for m in IDENTITY["measured"])
    exact = len(IDENTITY["measured"]) - normalized
    print(f"PASS: {len(IDENTITY['source_files'])} source files, {routes} runtime/workload/scale routes, "
          f"{exact} exact measured-source identities, {normalized} docstring-normalized identities.")
    print("Source and route verification only; runtimes were not executed.")


def parse_checksum(profile, target, output):
    if profile in EPIC:
        number = r"[-+]?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?"
        matches = re.findall(r"^(?:" + re.escape(target) + r" returned (" + number + r")|(" + number + r") \((?:int|float)\))\s*$", output, re.M)
        if len(matches) != 1:
            raise ValueError("ambiguous Verse compiler output")
        value = next(v for v in matches[0] if v)
    else:
        lines = [s.strip() for s in output.splitlines() if s.strip() and not s.startswith("Godot Engine v")]
        if len(lines) != 1:
            raise ValueError("expected one scalar result")
        value = lines[0]
    return Decimal(value)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verify-sources", action="store_true")
    parser.add_argument("--list", action="store_true", help="list workload fixtures and checksums")
    parser.add_argument("--runtime", choices=PROFILES)
    parser.add_argument("--workload", choices=list(REGISTRY))
    parser.add_argument("--scale", choices=("small", "default", "large"), default="default")
    parser.add_argument("--exe", help="runtime executable or name on PATH; for C++/C#, supply the applicable compiled kernel executable")
    parser.add_argument("--describe", action="store_true", help="display the public invocation recipe without executing")
    parser.add_argument("--batches", type=int, default=1)
    parser.add_argument("--warmups", type=int, default=0)
    parser.add_argument("--samples", type=int, default=1)
    parser.add_argument("--timeout", type=float, default=120)
    args = parser.parse_args()
    if args.verify_sources:
        verify()
        return 0
    if args.list:
        for wid, data in REGISTRY.items():
            print(wid, data["title"], data["scales"])
        return 0
    if not args.runtime or not args.workload:
        parser.error("choose --runtime and --workload")
    if args.scale not in REGISTRY[args.workload]["scales"]:
        parser.error("requested scale is not defined")
    if args.batches < 1 or args.warmups < 0 or args.samples < 1 or args.timeout <= 0:
        parser.error("invalid sample count or timeout")
    route = plan(args.runtime, args.workload, args.scale)
    if args.describe:
        print(json.dumps({k: v for k, v in route.items() if k != "generated"} |
                         {"generated_script": route["generated"] is not None}, indent=2))
        return 0
    executable = shutil.which(args.exe or (sys.executable if args.runtime == "python" else ""))
    if not executable:
        parser.error("provide --exe for the runtime; no automatic SDK discovery")
    executable = str(Path(executable).resolve())
    scratch = ROOT / ".runs"
    scratch.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="versebench-", dir=scratch) as temp:
        src = ROOT / route["source"]
        if route["generated"] is not None:
            src = Path(temp) / (args.workload + ".verse")
            src.write_bytes(route["generated"])
        command = [executable] + [a.replace("{source}", str(src)) for a in route["argv"]]
        batches = []
        for _ in range(args.batches):
            measured, warmups = [], []
            for index in range(args.warmups + args.samples):
                start = time.perf_counter_ns()
                p = subprocess.run(command, capture_output=True, text=True, timeout=args.timeout)
                ns = time.perf_counter_ns() - start
                if p.returncode or p.stderr.strip():
                    raise RuntimeError(f"exit {p.returncode}: {p.stderr}")
                value = parse_checksum(args.runtime, route["target"], p.stdout)
                if value != route["checksum"]:
                    raise ValueError(f"checksum {value} != {route['checksum']}")
                (warmups if index < args.warmups else measured).append(ns)
            batches.append({"warmups_ns": warmups, "measured_ns": measured})
    values = [n for batch in batches for n in batch["measured_ns"]]
    exe_hash = digest(Path(executable).read_bytes())
    selected = next((m for m in IDENTITY["measured"] if args.scale == "default" and
                     m["profile"] == args.runtime and m["workload"] == args.workload), None)
    print(json.dumps({"status": "PASS", "workload": args.workload, "profile": args.runtime, "scale": args.scale,
                      "timing_mode": "process-to-result", "classification": "local reproduction; not controlled qualification",
                      "checksum": route["checksum"], "source_sha256": route["source_sha256"],
                      "executable_sha256": exe_hash, "matches_published_executable": None if selected is None else
                      exe_hash == selected["executable_sha256"], "batches": batches,
                      "median_ms": statistics.median(values) / 1000000}, indent=2))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
