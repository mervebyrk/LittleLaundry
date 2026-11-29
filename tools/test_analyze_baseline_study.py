#!/usr/bin/env python3
# coding: utf-8
"""Synthetic fixtures only. These are validation tests, never human observations."""
import csv
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import analyze_baseline_study as study


class BaselineAnalysisTests(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory(prefix='ll-synthetic-study-')
        self.path = Path(self.folder.name) / 'synthetic.csv'
        self.rows = []
        for n in range(1, 6):
            for arm in ('A', 'B'):
                active = '60' if arm == 'A' else '15'
                first = 'A' if n % 2 else 'B'
                row = dict.fromkeys(study.COLUMNS, '')
                row.update(participant_id='P%02d' % n, session_id='synthetic-only', arm=arm,
                           included='true', order_position='1' if arm == first else '2',
                           build_sha='a' * 40, device='synthetic-desktop', language='tr',
                           motion='normal', experience='new', active_s=active, waiting_s='0',
                           pause_s='0', wall_s=active, gold_before='100',
                           gold_after='116' if arm == 'A' else '105',
                           gross_gold='16' if arm == 'A' else '5', other_income_gold='0',
                           package_spend_gold='0', consumed_cost_gold='10.833333' if arm == 'A' else '0',
                           completed='true', errors='0', help_uses='0', replay_intent='4',
                           stock_anxiety='2', notes='SYNTHETIC VALIDATION FIXTURE, NOT A HUMAN SESSION')
                self.rows.append(row)

    def tearDown(self):
        self.folder.cleanup()

    def write(self):
        with self.path.open('w', encoding='utf-8', newline='') as handle:
            writer = csv.DictWriter(handle, fieldnames=study.COLUMNS)
            writer.writeheader()
            writer.writerows(self.rows)

    def report(self, source='synthetic'):
        self.write()
        return study.analyze(self.path, source)

    def test_fractional_dose_value_is_not_a_second_wallet_charge(self):
        r = self.report()
        self.assertEqual(r['arms']['A']['net_gold_median'], '5.166667')
        self.assertEqual(r['arms']['A']['net_active_gpm_median'], '5.166667')
        self.assertEqual(r['arms']['B']['net_active_gpm_median'], '20.000000')
        self.assertEqual(r['paired_A_minus_B']['net_active_gpm_median'], '-14.833333')

    def test_synthetic_cohort_is_never_human_review_evidence(self):
        r = self.report()
        self.assertEqual(r['status'], 'synthetic_only')
        self.assertFalse(r['eligible_for_manual_review'])

    def test_complete_pair_shape_allows_manual_review_only_when_declared_human(self):
        r = self.report('human')
        self.assertEqual(r['complete_pairs'], 5)
        self.assertTrue(r['eligible_for_manual_review'])
        self.assertEqual(r['order_balance'], {'A_first': 3, 'B_first': 2})

    def test_empty_template_has_no_invented_results(self):
        self.rows = []
        r = self.report('human')
        self.assertEqual(r['status'], 'no_human_data')
        self.assertIsNone(r['arms']['A']['net_active_gpm_median'])
        self.assertFalse(r['eligible_for_manual_review'])

    def test_missing_arm_is_incomplete(self):
        self.rows.pop()
        self.assertFalse(self.report('human')['eligible_for_manual_review'])

    def test_four_people_are_not_the_requested_minimum(self):
        self.rows = self.rows[:8]
        self.assertFalse(self.report('human')['eligible_for_manual_review'])

    def test_duplicate_arm_is_not_counted_as_more_people(self):
        self.rows.append(self.rows[0].copy())
        with self.assertRaises(study.StudyError): self.report()

    def test_different_builds_cannot_be_pooled(self):
        self.rows[1]['build_sha'] = 'b' * 40
        with self.assertRaises(study.StudyError): self.report()

    def test_pair_settings_must_match(self):
        self.rows[1]['motion'] = 'reduced'
        with self.assertRaises(study.StudyError): self.report()

    def test_nonfinite_and_zero_time_are_rejected(self):
        for value in ('NaN', 'Infinity', '-1', '0'):
            self.rows[0]['active_s'] = value
            with self.assertRaises(study.StudyError): self.report()

    def test_overlapping_time_categories_are_rejected(self):
        self.rows[0]['waiting_s'] = '40'
        with self.assertRaises(study.StudyError): self.report()

    def test_wrong_wallet_and_material_free_cost_are_rejected(self):
        self.rows[0]['gold_after'] = '105'
        with self.assertRaises(study.StudyError): self.report()
        self.rows[0]['gold_after'] = '116'
        self.rows[1]['consumed_cost_gold'] = '1'
        with self.assertRaises(study.StudyError): self.report()

    def test_excluded_attempts_keep_reason_without_becoming_observations(self):
        row = self.rows[0].copy()
        row.update(included='false', active_s='', notes='Interrupted; retained as excluded synthetic attempt')
        self.rows.append(row)
        r = self.report()
        self.assertEqual(r['included_rows'], 10)
        self.assertEqual(r['excluded_rows'], 1)
        self.rows[-1]['notes'] = ''
        with self.assertRaises(study.StudyError): self.report()

    def test_missing_optional_rating_is_not_zero(self):
        for row in self.rows: row['replay_intent'] = ''
        r = self.report()
        self.assertIsNone(r['arms']['A']['replay_intent_median'])
        self.assertEqual(r['arms']['A']['replay_intent_responses'], 0)

    def test_failed_attempt_stays_in_net_cost_and_completion_count(self):
        self.rows[0].update(completed='false', gross_gold='0', gold_after='100')
        r = self.report()
        self.assertEqual(r['arms']['A']['attempts'], 5)
        self.assertEqual(r['arms']['A']['completed'], 4)

    def test_unbalanced_order_is_not_review_ready(self):
        for row in self.rows: row['order_position'] = '1' if row['arm'] == 'A' else '2'
        self.assertFalse(self.report('human')['eligible_for_manual_review'])

    def test_empty_cli_reports_pending_with_non_success_exit(self):
        self.rows = []
        self.write()
        output = self.path.with_suffix('.json')
        p = subprocess.run([sys.executable, str(Path(study.__file__)), str(self.path),
                            '--source', 'human', '--output', str(output)], stdout=subprocess.PIPE)
        self.assertEqual(p.returncode, 2)
        self.assertEqual(json.loads(output.read_text(encoding='utf-8'))['status'], 'no_human_data')


    def main_rows(self):
        self.rows = [r for r in self.rows if r['arm'] == 'A']
        for row in self.rows:
            row.update(arm='M', order_position='1', gold_before='12', gold_after='12',
                       gross_gold='0', consumed_cost_gold='0')

    def main_report(self, source='synthetic'):
        self.write()
        return study.analyze(self.path, source, 'main')

    def test_main_zero_paid_delivery_is_valid_and_separate(self):
        self.main_rows()
        r = self.main_report()
        self.assertEqual(r['arms']['M']['completed'], 5)
        self.assertEqual(r['arms']['M']['net_gold_median'], '0.000000')
        self.assertIsNone(r['paired_A_minus_B'])
        self.assertFalse(r['eligible_for_manual_review'])
        self.assertTrue(self.main_report('human')['eligible_for_manual_review'])

    def test_main_recovery_income_and_consumption_are_separate(self):
        self.main_rows()
        for row in self.rows:
            row.update(other_income_gold='10', package_spend_gold='5',
                       gold_after='17', consumed_cost_gold='2.5')
        r = self.main_report()
        self.assertEqual(r['arms']['M']['net_gold_median'], '-2.500000')
        self.assertEqual(r['arms']['M']['net_session_gold_median'], '7.500000')

    def test_main_wrong_wallet_and_second_order_are_rejected(self):
        self.main_rows()
        self.rows[0]['gold_before'] = '100'
        with self.assertRaises(study.StudyError): self.main_report()
        self.rows[0]['gold_before'] = '12'
        self.rows[0]['order_position'] = '2'
        with self.assertRaises(study.StudyError): self.main_report()

    def test_main_does_not_accept_paired_arm(self):
        with self.assertRaises(study.StudyError): self.main_report()

    def test_main_empty_template_stays_pending(self):
        self.rows = []
        r = self.main_report('human')
        self.assertEqual(r['status'], 'no_human_data')
        self.assertIsNone(r['arms']['M']['net_wall_gpm_median'])

    def test_main_duplicate_person_and_four_people_do_not_complete_sample(self):
        self.main_rows()
        self.rows.pop()
        self.assertFalse(self.main_report('human')['eligible_for_manual_review'])
        self.rows.append(self.rows[0].copy())
        with self.assertRaises(study.StudyError): self.main_report()


if __name__ == '__main__':
    unittest.main()
