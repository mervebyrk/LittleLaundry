#!/usr/bin/env python3
"""Run shipped rendered InputEvent flows sequentially, with real completion gates."""
import argparse
import json
from pathlib import Path
from run_model_regressions import run_test

TESTS = {
    "test_storybook_pilot_ui.gd": r"Storybook pilot UI: \d+ checks, 0 failures",
    "test_care_workspace_ui.gd": r"Care workspace UI: \d+ checks, 0 failures, 2 orders",
    "test_baseline_study_ui.gd": r"Baseline study UI: \d+ checks, 0 failures, 3 arms",
    # The general suite instantiates real UI scenes; run it with a renderer.
    "run_tests.gd": r"PASS: 37 Little Laundry",
    "test_sewing_storyboard_ui.gd": r"Sewing storyboard UI: \d+ checks, 0 failures, \d+ cases",
    "test_other_job_motion_ui.gd": r"Other job motion UI: \d+ checks, 0 failures, \d+ cases",
    "test_packing_geometry_ui.gd": r"Packing geometry UI: \d+ checks, 0 failures, \d+ cases, \d+ transfers",
    "test_packing_animation_ui.gd": r"Packing animation UI: \d+ checks, 0 failures, \d+ cases",
    "test_four_customer_jobs_ui.gd": r"Four customer jobs UI: \d+ checks, 0 failures, \d+ cases",
    "test_legacy_variant_resume_ui.gd": r"Legacy variant UI: \d+ checks, 0 failures, \d+ cases",
    "test_life_regeneration_ui.gd": r"Life regeneration UI: \d+ checks, 0 failures, \d+ cases",
    "test_paid_stock_recovery_ui.gd": r"Paid stock recovery UI: \d+ checks, 0 failures, \d+ cases",
    "test_optional_work_switch_ui.gd": r"Optional work switch UI: \d+ checks, 0 failures",
    "test_paid_care_ui.gd": r"Paid care UI: \d+ checks, 0 failures, \d+ cases",
    "test_practice_layout_ui.gd": r"Practice layout UI: \d+ checks, 0 failures",
    "test_notebook_practice_ui.gd": r"Notebook practice UI: \d+ checks, 0 failures, \d+ cases",
    "test_customer_offers_ui.gd": r"Customer offers UI: \d+ checks, 0 failures, \d+ cases",
    "test_work_large_text_ui.gd": r"Work large text UI: \d+ checks, 0 failures, \d+ views",
    "test_mobile_header_ui.gd": r"Mobile header UI: \d+ checks, 0 failures, \d+ views",
    "test_all_products_large_ui.gd": r"All products large UI: \d+ checks, 0 failures, \d+ product cases",
    "test_mobile_teaching_ui.gd": r"Mobile teaching UI: \d+ checks, 0 failures",
    "test_mobile_density_ui.gd": r"Mobile density UI: \d+ checks, 0 failures",
    "test_background_resume_ui.gd": r"Background resume UI: \d+ checks, 0 failures, \d+ checkpoints",
    "test_accessible_fabric_ui.gd": r"Accessible fabric UI: \d+ checks, 0 failures",
    "test_release_receipt_goals_ui.gd": r"Release receipt goals UI: \d+ checks, 0 failures",
    "test_release_legacy_side_ui.gd": r"Release legacy side UI: \d+ checks, 0 failures",
    "test_final_chapter_chain_ui.gd": r"Final chapter chain UI: \d+ checks, 0 failures, \d+ orders, \d+ restarts",
    "test_final_chapter_replay_ui.gd": r"Final chapter replay UI: \d+ checks, 0 failures",
    "test_work_action_guards_ui.gd": r"Work action guards UI: \d+ checks, 0 failures",
    "test_focused_work_ui.gd": r"Focused work UI: \d+ checks, 0 failures",
    "test_work_stages_ui.gd": r"Work stages UI: \d+ checks, 0 failures",
    "test_mobile_navigation_ui.gd": r"Mobile navigation UI: \d+ checks, 0 failures",
    "test_legacy_reward_receipt_ui.gd": r"Legacy reward receipt UI: \d+ checks, 0 failures",
    "test_reward_quote_ui.gd": r"Reward quote UI: \d+ checks, 0 failures",
    "test_purchase_routes_ui.gd": r"Purchase routes UI: \d+ checks, 0 failures",
    "test_release_chain_ui.gd": r"Release chain UI: \d+ checks, 0 failures, \d+ orders",
    "test_home_layout_ui.gd": r"Home layout UI: \d+ checks, 0 failures",
    "test_delivery_results_ui.gd": r"Delivery results UI: \d+ checks, 0 failures",
    "test_product_life_policy_ui.gd": r"Product policy pointer UI: \d+ checks, 0 failures",
    "test_stale_material_purchase_ui.gd": r"Stale material purchase UI: \d+ checks, 0 failures",
    "test_chapter_ui_playthrough.gd": r"PASS: actual UI chapter playthrough;",
    "test_notebook_ui.gd": r"PASS: \d+ notebook UI/catalogue/persistence checks",
    "test_chapter_map_ui.gd": r"PASS: \d+ chapter map UI/receipt/persistence checks",
    "test_gold_materials_ui.gd": r"Material plan pointer UI: \d+ checks, 0 failures",
    "test_material_plan_layout_ui.gd": r"Material plan layout: \d+ checks, 0 failures",
    "test_recovery_ui.gd": r"Wash-only sock UI: \d+ checks, 0 failures",
    "test_recovery_layout_ui.gd": r"Wash-only sock layout: \d+ checks, 0 failures",
    "test_supply_sort_ui.gd": r"Supply sort pointer UI: \d+ checks, 0 failures",
    "test_supply_sort_layout_ui.gd": r"Supply sort layout: \d+ checks, 0 failures",
    "test_order_economy_ui.gd": r"Order economy pointer UI: \d+ checks, 0 failures",
}
if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot", default="/Applications/Godot.app/Contents/MacOS/Godot")
    parser.add_argument("--output", default="/tmp/ll-fix29-ui")
    parser.add_argument("--timeout", type=int, default=360)
    parser.add_argument("--tests", nargs="*", choices=list(TESTS))
    args = parser.parse_args()
    args.native = True
    Path(args.output).mkdir(parents=True, exist_ok=True)
    results = []
    for name in (args.tests or TESTS):
        result = run_test(name, TESTS[name], args)
        results.append(result)
        Path(args.output, "summary.json").write_text(json.dumps(results, indent=2), encoding="utf-8")
        print(("PASS " if result["passed"] else "FAIL ") + name, flush=True)
        if not result["passed"]:
            print(json.dumps(result), flush=True)
    raise SystemExit(0 if all(item["passed"] for item in results) else 1)
