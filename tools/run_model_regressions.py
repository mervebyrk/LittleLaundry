#!/usr/bin/env python3
"""Run complete Godot model scripts; reject log errors and bounded timeouts."""
import argparse
import concurrent.futures
import json
from pathlib import Path
import re
import subprocess

TESTS = {
    "test_four_customer_jobs.gd": r"Four customer jobs: \d+ checks, 0 failures",
    "simulate_paid_economy.gd": r"Paid economy audit: \d+ rows repeated twice, \d+ paid jobs, \d+ checks, 0 failures",
    "test_legacy_variant_resume.gd": r"Legacy variant resume: \d+ checks, 0 failures",
    "test_life_regeneration.gd": r"Life regeneration: \d+ checks, 0 failures",
    "test_paid_stock_recovery.gd": r"Paid stock recovery: \d+ checks, 0 failures",
    "test_paid_care.gd": r"Paid care: \d+ checks, 0 failures",
    "test_notebook_practice.gd": r"Notebook practice: \d+ checks, 0 failures",
    "test_customer_offers.gd": r"Customer offers: \d+ checks, 0 failures",
    "test_reward_contract.gd": r"Reward contract: \d+ checks, 0 failures",
    "test_material_purchase_contract.gd": r"Material purchase contract: \d+ checks, 0 failures",
    "test_shared_order_access.gd": r"Shared order access: \d+ checks, 0 failures",
    "test_chapter_catalog_contract.gd": r"Chapter catalog contract: \d+ checks, 0 failures",
    "build_result_ui_fixtures.gd": r"Result fixtures: failures=0",
    "run_tests.gd": r"PASS: 37 Little Laundry",
    "test_chapter_progression.gd": r"PASS:",
    "test_chapter_orders.gd": r"PASS:",
    "test_chapter_delivery.gd": r"PASS: real delivery",
    "test_save_migration.gd": r"PASS: 308 save",
    "test_gold_materials.gd": r"Gold materials: \d+ checks, 0 failures",
    "test_recovery_job.gd": r"Wash-only socks: \d+ checks, 0 failures",
    "test_supply_sort.gd": r"Supply sort: \d+ checks, 0 failures",
    "test_order_economy.gd": r"Order economy: \d+ checks, 0 failures",
    "test_product_life_policy.gd": r"Product life policy: \d+ checks, 0 failures",
    "test_starter_economy.gd": r"Starter economy:.*failures=0",
    "test_wash_completion.gd": r"Wash completion / optional side-job regression failures: 0",
    "simulate_reward_scenarios.gd": r"Scenario simulation:.*0 failures",
}

def run_test(name, marker, args):
    root = Path(__file__).resolve().parent.parent
    out = Path(args.output)
    log = out / (name + ".log")
    cmd = [args.godot] + ([] if getattr(args, "native", False) else ["--headless"]) + ["--path", str(root), "--log-file", str(log),
           "--script", "res://tools/" + name]
    # No --quit-after: run_tests and wash-completion have asynchronous work.
    try:
        result = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                timeout=args.timeout)
        output = result.stdout.decode("utf-8", errors="replace")
        errors = [line for line in output.splitlines()
                  if ("ERROR:" in line or "FAIL:" in line)
                  and 'ERROR: Condition "ret != noErr" is true.' not in line]
        ok = result.returncode == 0 and not errors and re.search(marker, output) is not None
        (out / (name + ".out")).write_text(output, encoding="utf-8")
        return {"test": name, "passed": ok, "exit": result.returncode, "errors": errors,
                "completion": [line for line in output.splitlines() if re.search(marker, line)]}
    except subprocess.TimeoutExpired:
        return {"test": name, "passed": False, "errors": ["timeout after %ss" % args.timeout]}

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot", default="/Applications/Godot.app/Contents/MacOS/Godot")
    parser.add_argument("--output", default="/tmp/ll-fix29-models")
    parser.add_argument("--timeout", type=int, default=180)
    args = parser.parse_args()
    Path(args.output).mkdir(parents=True, exist_ok=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        futures = [pool.submit(run_test, name, marker, args) for name, marker in TESTS.items()]
        results = [future.result() for future in futures]
    Path(args.output, "summary.json").write_text(json.dumps(results, indent=2), encoding="utf-8")
    for result in results:
        print(("PASS " if result["passed"] else "FAIL ") + result["test"])
        if not result["passed"]:
            print(json.dumps(result))
    raise SystemExit(0 if all(item["passed"] for item in results) else 1)
