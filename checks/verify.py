"""Run the two projects headlessly and compare the full Godot and Python state graphs."""
import argparse
import json
import re
import struct
import subprocess
import sys
from pathlib import Path
from oracle import ROOT, movement, patterns, require, step, verify

ENGINE = "Godot Engine v4.7.2.stable.official.ed1daf0bf"
KNOWN = ('ERROR: Condition "ret != noErr" is true. Returning: ""\n'
         '   at: get_system_ca_certificates (platform/macos/os_macos.mm:1035)')
FRAMES = ("starter cover guide01 guide02 guide03 locked opening preview spent rewind_hint "
          "over_par flips wrong_faces final_start pin_preview miss final_hint first_move "
          "paired_pins weave sealed complete brocade all_patterns").split()


def check_frames(folder, oracle):
    names = sorted(p.stem for p in folder.glob("*.png"))
    require(names == sorted(FRAMES), "Capture list does not match")
    for name in names:
        raw = (folder / (name + ".png")).read_bytes()
        require(raw.startswith(b"\x89PNG\r\n\x1a\n") and struct.unpack(">II", raw[16:24]) == (1600, 1000),
                "Bad PNG: " + name)
    journal = json.loads((folder / "turns.json").read_text(encoding="utf-8"))
    profile = json.loads((folder / "progress-fixture.json").read_text(encoding="utf-8"))
    require(profile == {"v": 1, "last": 7, "medals": [3]*12}, "Progress fixture differs")
    expected = []
    for n, (p, proof) in enumerate(zip(patterns(), oracle["patterns"]), 1):
        state = p["start"]
        for d, ch in enumerate(proof["common"]["path"], 1):
            state = step(state, movement(p["cards"][int(ch)-1]))
            expected.append(dict(level=n, step=d, card=int(ch), now=list(state),
                                 status="won" if d == p["par"] else "live"))
    require(journal == expected, "Replay and independent solver diverge")
    print("CAPTURES files=24 size=1600x1000 journal_rows=71 synthetic_profile=OK")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--engine", default="godot", help="Godot 4.7.2 executable")
    ap.add_argument("--capture", type=Path, help="Write evidence to a NEW directory")
    ap.add_argument("--bench", action="store_true", help="Also time 48 CPU frame builds")
    args = ap.parse_args()
    folder = args.capture.resolve() if args.capture else None
    if folder:
        require(not folder.exists(), "Use a new capture folder to preserve previous runs")
        folder.mkdir(parents=True)
    truth = verify()
    baseline = json.loads((ROOT / "evidence/search.json").read_text(encoding="utf-8"))
    require(json.loads(json.dumps(truth)) == baseline, "Saved search evidence differs")
    print("ORACLE", json.dumps(truth["totals"], sort_keys=True))
    print("EXPECTED ENGINE", ENGINE)
    observations = []

    def launch(project, script="", capture=False):
        cmd = [args.engine, "--headless", "--path", str(ROOT/project)]
        tag = project + "/" + (script or "main.tscn[120]")
        if script:
            cmd.extend(["--script", "res://" + script])
        else:
            cmd.extend(["--quit-after", "120"])
        if capture and folder:
            cmd.extend(["--", str(folder)])
        p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           text=True, encoding="utf-8", timeout=90, check=False)
        raw = p.stdout
        print("RUN", tag, "exit=" + str(p.returncode))
        if KNOWN in raw:
            count = raw.count(KNOWN)
            observations.extend([tag] * count)
            raw = raw.replace(KNOWN, "")
        print(raw.strip())
        require(p.returncode == 0, tag+" engine exited with error")
        require(ENGINE in raw, tag+" wrong engine")
        require(not re.search(r"(?im)^\s*(?:ERROR:|.*SCRIPT ERROR|.*PARSE ERROR|.*FATAL|WARNING:|FAIL\b|.*EXCEPTION)", raw),
                tag+" unclassified engine diagnostic")
        return raw

    launch("starter")
    launch("reference")
    starter = launch("starter", "inspect.gd", True)
    require("STARTER patterns=12 cards=46 checks=76 failures=0" in starter, "Starter test incomplete")
    graph = launch("reference", "exhaustive.gd")
    found = [json.loads(s[6:]) for s in graph.splitlines() if s.startswith("LEVEL ")]
    require("GRAPH levels=12 failures=0" in graph and found == [p["common"] for p in truth["patterns"]],
            "Graph signatures differ")
    print("CROSSCHECK 12/12 signed-state graphs and shortest suffixes MATCH")
    replay = launch("reference", "replay.gd", True)
    require("CAMPAIGN optimal_steps=71 best_stars=36 sealed=12" in replay, "Missing perfect campaign")
    require("REPLAY cases=10 keys=127 pointer=43 plates=23 checks=366 failures=0" in replay, "Replay incomplete")
    if folder:
        require("DISK synthetic_profile=roundtrip_ok" in replay, "Missing round trip")
        check_frames(folder, truth)
    elif (ROOT / "evidence/frames").is_dir():
        print("Reviewing supplied images and trace from the capture run.")
        check_frames(ROOT / "evidence/frames", truth)
    if args.bench:
        sample = launch("reference", "performance.gd")
        require("RENDER_CHECK failures=0" in sample, "Render test incomplete")
    print("SEPARATE DIAGNOSTIC count=" + str(len(observations)), ", ".join(observations))
    if observations:
        print(KNOWN)
    print("PASS selvedge | unclassified_engine_diagnostics=0")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.TimeoutExpired) as exc:
        print("BLOCKED", exc, file=sys.stderr)
        sys.exit(1)
