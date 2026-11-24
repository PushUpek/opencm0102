#!/usr/bin/env python3
"""Verify Stage 7 (versioned save, 5-season integrity/memory/perf, raylib app, coverage report)."""
from datetime import datetime, timezone
import json
import re
import subprocess
from pathlib import Path
from run import ROOT, TARGET, digest

VA_RE = re.compile(r"\b0x00[4-9A-Fa-f][0-9A-Fa-f]{5}\b|\b00[4-9A-Fa-f][0-9A-Fa-f]{5}\b")


def main():
    assert digest(ROOT / "game/cm0102.exe") == TARGET

    # 1. Verify strict architecture boundary: zero raylib imports in src/sim/ or src/legacy/
    for sub in ("src/sim", "src/legacy"):
        bad = [
            str(p.relative_to(ROOT))
            for p in sorted((ROOT / sub).glob("**/*.odin"))
            if any(line.lstrip().startswith("import") and "raylib" in line.lower() for line in p.read_text().splitlines())
        ]
        assert not bad, f"raylib import leaked into {sub}: {bad}"

    # 2. Verify raylib desktop app builds cleanly
    app_bin = ROOT / "build/opencm0102"
    app_build = subprocess.run(
        ["odin", "build", "src/app", "-o:speed", f"-out:{app_bin}"],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    assert app_build.returncode == 0, f"src/app build failed: {app_build.stderr}"
    app_size = app_bin.stat().st_size

    # 3. Run Stage 7 save roundtrip & 5-season integrity/memory/perf checkers twice
    checks_out = []
    for cid, tool, args, expect in [
        ("stage7_save_roundtrip", "tools/check_save_roundtrip", ["game/Data", "build/random-table.bin"], "save_roundtrip=true format=CMSV_v1"),
        ("stage7_multi_season", "tools/check_multi_season", ["game/Data", "build/random-table.bin"], "multi_season=true seasons=5 matches=1900"),
    ]:
        bin_p = ROOT / "build" / cid
        b = subprocess.run(["odin", "build", tool, "-o:speed", f"-out:{bin_p}"], cwd=ROOT, capture_output=True, text=True)
        assert b.returncode == 0, b.stderr
        r1 = subprocess.run([str(bin_p)] + args, cwd=ROOT, capture_output=True, text=True)
        r2 = subprocess.run([str(bin_p)] + args, cwd=ROOT, capture_output=True, text=True)
        assert r1.returncode == 0 and r2.returncode == 0, r1.stderr
        assert expect in r1.stdout, r1.stdout
        assert "leaks=0 mismatches=0" in r1.stdout and "leaks=0 mismatches=0" in r2.stdout
        checks_out.append({
            "id": cid,
            "tool": tool,
            "summary_line": r1.stdout.strip().splitlines()[-1],
            "zero_leaks_verified": True,
        })

    # 4. Compute repository coverage inventory
    sim_files = sorted((ROOT / "src/sim").glob("**/*.odin"))
    legacy_files = sorted((ROOT / "src/legacy").glob("**/*.odin"))
    app_files = sorted((ROOT / "src/app").glob("**/*.odin"))

    va_set = set()
    for p in sim_files + legacy_files:
        for m in VA_RE.findall(p.read_text()):
            norm = m.lower().removeprefix("0x")
            va_set.add("0x" + norm)

    checks_manifest = json.loads((ROOT / "tools/audit/checks.json").read_text())["checks"]
    core_count = sum(1 for e in checks_manifest if e.get("profile") == "core" and not e.get("known_red"))
    known_red_count = sum(1 for e in checks_manifest if e.get("known_red") or e.get("profile") == "known-red")

    report = {
        "status": "accepted_stage7_integration",
        "stage": "Stage 7",
        "date": datetime.now(timezone.utc).isoformat(),
        "target_sha256": TARGET,
        "architecture_boundary_verified": True,
        "raylib_app_built": True,
        "raylib_app_binary_bytes": app_size,
        "raylib_app_sha256": digest(app_bin),
        "coverage": {
            "odin_sim_files": len(sim_files),
            "odin_legacy_files": len(legacy_files),
            "odin_app_files": len(app_files),
            "total_odin_source_files": len(sim_files) + len(legacy_files) + len(app_files),
            "distinct_cm0102_va_references_in_src": len(va_set),
            "manifest_total_checks": len(checks_manifest),
            "manifest_core_checks": core_count,
            "manifest_known_red_checks": known_red_count,
        },
        "checks": checks_out,
        "known_unported_systems": [
            "Import/export of original CM 01/02 .sav files (PLAN.md §7 marks this as a separate optional track; Stage 7 provides our own versioned CMSV v1 save format with FNV-1a checksum).",
            "Full economy/transfers/contracts/negotiations, training attribute progression, aging/retirements/newgens, and cup/European competitions (Stage 6B expansion track).",
            "In-match red-card 10-man continuation, executed in-match penalty kick, extra time, and penalty shootouts in full-match tick-by-tick captures (standalone component/oracle verified; full-match captures remain open).",
            "Live 2D/commentary match screen inside raylib app wired directly to the tick-by-tick Stage 5 loop (current raylib app drives the Stage 6 daily/season loop with Table, Squad, Fixtures, and CMSV v1 Save/Load).",
            "7 historical known-red legacy/partial captures preserved in checks.json.",
        ],
        "script_sha256": digest(Path(__file__)),
    }

    dest = ROOT / "research/experiments/stage7-integration-result.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    print(
        "STAGE 7 VERIFIED:",
        f"src_files={report['coverage']['total_odin_source_files']},",
        f"va_refs={report['coverage']['distinct_cm0102_va_references_in_src']},",
        f"app_bytes={app_size},",
        "leaks=0, architecture_boundary=clean.",
    )


if __name__ == "__main__":
    main()
