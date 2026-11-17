#!/usr/bin/env python3
"""Kill only owned native Godot workers mid-animation, then validate fresh-process resume."""
import argparse
import json
import re
import subprocess
import time
from pathlib import Path


def run_case(args, root, folder, case):
    folder.mkdir(parents=True)
    base = [args.godot, "--path", str(root), "--script", "res://tools/test_process_resume_worker.gd"]
    ready = folder / "ready.json"
    prepare_log = folder / "prepare.log"
    with prepare_log.open("w", encoding="utf-8") as log:
        command = base + ["--log-file", str(folder / "godot-prepare.log"), "--", "--stage", "prepare", "--case", case, "--output", str(folder)]
        worker = subprocess.Popen(command, stdout=log, stderr=subprocess.STDOUT)
        deadline = time.monotonic() + args.timeout
        prepared = False
        while worker.poll() is None and time.monotonic() < deadline:
            if ready.exists():
                try:
                    prepared = json.loads(ready.read_text(encoding="utf-8")).get("animation_busy") is True
                except (ValueError, OSError):
                    prepared = False
                if prepared:
                    break
            time.sleep(0.1)
        if not prepared:
            if worker.poll() is None:
                worker.kill()
            worker.wait(timeout=10)
            return {"case": case, "passed": False, "reason": "no valid native kill checkpoint", "exit": worker.returncode}
        worker.kill()  # Owned Popen only; never searches/kills the user's game.
        code = worker.wait(timeout=10)
    prepare_text = prepare_log.read_text(encoding="utf-8")
    if code != -9 or re.search(r"(?:SCRIPT ERROR:|ERROR:|handle_crash:)", prepare_text):
        return {"case": case, "passed": False, "reason": "prepare failed or did not receive SIGKILL", "exit": code}
    resume_log = folder / "resume.log"
    command = base + ["--log-file", str(folder / "godot-resume.log"), "--", "--stage", "resume", "--case", case, "--output", str(folder)]
    with resume_log.open("w", encoding="utf-8") as log:
        resumed = subprocess.run(command, stdout=log, stderr=subprocess.STDOUT, timeout=args.timeout)
    text = resume_log.read_text(encoding="utf-8")
    result_path = folder / "resume-result.json"
    result = json.loads(result_path.read_text(encoding="utf-8")) if result_path.exists() else {}
    passed = (resumed.returncode == 0 and result.get("passed") is True and
              "Process resume worker: PASS " + case in text and
              not re.search(r"(?:SCRIPT ERROR:|ERROR:|handle_crash:)", text))
    return {"case": case, "passed": passed, "kill_exit": code, "resume_exit": resumed.returncode,
            "checks": result.get("checks", 0), "artifacts": str(folder)}


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot", default="/Applications/Godot.app/Contents/MacOS/Godot")
    parser.add_argument("--output", default="/tmp/ll-process-resume")
    parser.add_argument("--timeout", type=int, default=120)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent.parent
    output = Path(args.output)
    run = output / ("run-%d" % int(time.time() * 1000000))
    output.mkdir(parents=True, exist_ok=True)
    results = []
    for case in ("product", "delivery"):
        try:
            result = run_case(args, root, run / case, case)
        except (subprocess.TimeoutExpired, OSError, ValueError) as error:
            result = {"case": case, "passed": False, "reason": str(error)}
        results.append(result)
        (output / "summary.json").write_text(json.dumps(results, indent=2), encoding="utf-8")
        print(("PASS " if result["passed"] else "FAIL ") + case, flush=True)
        if not result["passed"]:
            print(json.dumps(result), flush=True)
            break
    raise SystemExit(0 if len(results) == 2 and all(r["passed"] for r in results) else 1)
