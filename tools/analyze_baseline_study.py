#!/usr/bin/env python3
# coding: utf-8
"""Validate observed baseline-v1 sessions and report paired game-gold rates."""
import argparse
import csv
from decimal import Decimal, InvalidOperation
import json
from pathlib import Path
import re
from statistics import median
import sys

COLUMNS = ('participant_id session_id arm included order_position build_sha device language motion experience '
           'active_s waiting_s pause_s wall_s gold_before gold_after gross_gold other_income_gold '
           'package_spend_gold consumed_cost_gold completed errors help_uses replay_intent stock_anxiety notes').split()
MONEY = 'gold_before gold_after gross_gold other_income_gold package_spend_gold consumed_cost_gold'.split()
TIMES = 'active_s waiting_s pause_s wall_s'.split()
PAIR_FIELDS = 'session_id build_sha device language motion experience'.split()
ZERO = Decimal(0)


class StudyError(ValueError):
    pass


def number(row, key, line, integer=False):
    try:
        value = Decimal(row[key])
    except (InvalidOperation, TypeError, KeyError):
        raise StudyError('row %d: invalid %s' % (line, key))
    if not value.is_finite() or value < 0 or (integer and value != value.to_integral_value()):
        raise StudyError('row %d: %s must be finite, nonnegative%s' % (line, key, ' integer' if integer else ''))
    return value


def boolean(text, key, line):
    if text not in ('true', 'false'):
        raise StudyError('row %d: %s must be true or false' % (line, key))
    return text == 'true'


def decimal_text(value):
    return format(value.quantize(Decimal('0.000001')), 'f') if value is not None else None


def med(rows, key):
    values = [r[key] for r in rows if r.get(key) is not None]
    return decimal_text(median(values)) if values else None


def analyze(path, source, mode="paired"):
    if mode not in ("paired", "main"):
        raise StudyError("mode must be paired or main")
    main_mode = mode == "main"
    if source not in ('human', 'synthetic'):
        raise StudyError('source must explicitly be human or synthetic')
    with Path(path).open(encoding='utf-8', newline='') as handle:
        reader = csv.DictReader(handle)
        if reader.fieldnames != COLUMNS:
            raise StudyError('CSV columns must exactly match baseline-v1 sessions.csv')
        raw = list(reader)
    rows, excluded, pairs = [], [], {}
    for line, raw_row in enumerate(raw, 2):
        if None in raw_row or any(raw_row[k] is None for k in COLUMNS):
            raise StudyError('row %d: missing or extra CSV cells' % line)
        row = {k: v.strip() for k, v in raw_row.items()}
        included = boolean(row['included'], 'included', line)
        if not re.fullmatch(r'P0[1-8]', row['participant_id']) or row['arm'] not in (('M',) if main_mode else ('A', 'B')):
            raise StudyError('row %d: invalid participant or arm' % line)
        if not included:
            if not row['notes']:
                raise StudyError('row %d: exclusion needs a reason' % line)
            excluded.append({'participant_id': row['participant_id'], 'arm': row['arm'], 'reason': row['notes']})
            continue
        if not re.fullmatch(r'[A-Za-z0-9_-]{1,40}', row['session_id']) or row['session_id'].lower().startswith('warmup'):
            raise StudyError('row %d: missing/invalid measured session ID' % line)
        if not re.fullmatch(r'[0-9a-f]{40}', row['build_sha']):
            raise StudyError('row %d: a full lowercase build SHA is required' % line)
        if not row['device'] or len(row['device']) > 80:
            raise StudyError('row %d: use a short anonymous device/OS label' % line)
        for field, allowed in [('language', ('tr', 'en')), ('motion', ('normal', 'reduced')), ('experience', ('new', 'returning'))]:
            if row[field] not in allowed:
                raise StudyError('row %d: invalid %s' % (line, field))
        row['order_position'] = int(number(row, 'order_position', line, True))
        if row['order_position'] not in ((1,) if main_mode else (1, 2)):
            raise StudyError('row %d: order_position must be 1 or 2' % line)
        for key in TIMES + MONEY:
            row[key] = number(row, key, line, key in MONEY and key != 'consumed_cost_gold')
        if row['active_s'] <= 0 or row['wall_s'] <= 0:
            raise StudyError('row %d: actual positive active/wall time is required' % line)
        if abs(row['active_s'] + row['waiting_s'] + row['pause_s'] - row['wall_s']) > Decimal('2'):
            raise StudyError('row %d: active + waiting + pause must reconcile to wall (2s tolerance)' % line)
        if row['gold_before'] != (12 if main_mode else 100) or (not main_mode and (row['other_income_gold'] != 0 or row['package_spend_gold'] != 0)):
            raise StudyError('row %d: invalid starting wallet or income/purchase for the selected protocol' % line)
        if row['gold_after'] != row['gold_before'] + row['gross_gold'] + row['other_income_gold'] - row['package_spend_gold']:
            raise StudyError('row %d: wallet conservation failed; do not subtract consumed value twice' % line)
        row['completed'] = boolean(row['completed'], 'completed', line)
        if not main_mode and row['completed'] and row['gross_gold'] <= 0:
            raise StudyError('row %d: a completed observed task must have its actual positive reward' % line)
        if not row['completed'] and not row['notes']:
            raise StudyError('row %d: incomplete task requires an observation/reason' % line)
        if row['arm'] == 'B' and row['consumed_cost_gold'] != 0:
            raise StudyError('row %d: the material-free sock arm cannot consume dose value' % line)
        for key in ('errors', 'help_uses'):
            row[key] = int(number(row, key, line, True))
        for key in ('replay_intent', 'stock_anxiety'):
            if row[key] == '':
                row[key] = None
            else:
                row[key] = number(row, key, line, True)
                if not 1 <= row[key] <= 5:
                    raise StudyError('row %d: %s must be 1-5 or blank' % (line, key))
        pair = pairs.setdefault(row['participant_id'], {})
        if row['arm'] in pair:
            raise StudyError('row %d: duplicate included participant/arm; retain excluded attempts with a reason' % line)
        pair[row['arm']] = row
        row['net_gold'] = row['gross_gold'] - row['consumed_cost_gold']
        row['net_session_gold'] = row['net_gold'] + row['other_income_gold']
        row['net_session_active_gpm'] = row['net_session_gold'] * 60 / row['active_s']
        row['net_session_wall_gpm'] = row['net_session_gold'] * 60 / row['wall_s']
        row['net_active_gpm'] = row['net_gold'] * 60 / row['active_s']
        row['net_wall_gpm'] = row['net_gold'] * 60 / row['wall_s']
        rows.append(row)
    if len({r['build_sha'] for r in rows}) > 1:
        raise StudyError('one baseline report must use one build SHA')
    complete_pairs = {}
    for participant, pair in pairs.items():
        if main_mode or len(pair) != 2:
            continue
        a, b = pair['A'], pair['B']
        if any(a[k] != b[k] for k in PAIR_FIELDS) or {a['order_position'], b['order_position']} != {1, 2}:
            raise StudyError('participant %s: paired source/settings/session/order mismatch' % participant)
        complete_pairs[participant] = pair
    a_first = sum(p['A']['order_position'] == 1 for p in complete_pairs.values())
    b_first = len(complete_pairs) - a_first
    structure_ready = (5 <= len(complete_pairs) <= 8 and len(complete_pairs) == len(pairs)
                       and abs(a_first - b_first) <= 1)
    if main_mode:
        structure_ready = 5 <= len(pairs) <= 8
    status = ('no_human_data' if not rows else
              'synthetic_only' if source == 'synthetic' else
              'ready_for_manual_review' if structure_ready else 'incomplete_human_observations')
    arms = {}
    for arm in (('M',) if main_mode else ('A', 'B')):
        values = [r for r in rows if r['arm'] == arm]
        arms[arm] = {'attempts': len(values), 'completed': sum(r['completed'] for r in values),
                     'active_s_median': med(values, 'active_s'), 'waiting_s_median': med(values, 'waiting_s'),
                     'wall_s_median': med(values, 'wall_s'), 'net_gold_median': med(values, 'net_gold'),
                     'net_session_gold_median': med(values, 'net_session_gold'),
                     'net_session_active_gpm_median': med(values, 'net_session_active_gpm'),
                     'net_session_wall_gpm_median': med(values, 'net_session_wall_gpm'),
                     'net_active_gpm_median': med(values, 'net_active_gpm'), 'net_wall_gpm_median': med(values, 'net_wall_gpm'),
                     'replay_intent_median': med(values, 'replay_intent'),
                     'replay_intent_responses': sum(r['replay_intent'] is not None for r in values),
                     'stock_anxiety_median': med(values, 'stock_anxiety'),
                     'stock_anxiety_responses': sum(r['stock_anxiety'] is not None for r in values),
                     'errors': sum(r['errors'] for r in values), 'help_uses': sum(r['help_uses'] for r in values)}
    deltas = [{'active_s': p['A']['active_s'] - p['B']['active_s'],
               'net_active_gpm': p['A']['net_active_gpm'] - p['B']['net_active_gpm']}
              for p in complete_pairs.values()]
    return {'protocol': 'baseline-main-v1' if main_mode else 'baseline-v1', 'mode': mode, 'source': source, 'status': status,
            'eligible_for_manual_review': source == 'human' and structure_ready,
            'included_rows': len(rows), 'excluded_rows': len(excluded), 'complete_pairs': len(complete_pairs),
            'order_balance': {'A_first': a_first, 'B_first': b_first},
            'build_sha': rows[0]['build_sha'] if rows else None, 'arms': arms,
            'paired_A_minus_B': None if main_mode else {'active_s_median': med(deltas, 'active_s'), 'net_active_gpm_median': med(deltas, 'net_active_gpm')},
            'limits': ['This is a small paired baseline, not causal retention/revenue evidence.',
                       'Warm-up and excluded attempts must not silently become measured sessions.',
                       'Review observed errors, feedback and fixture limitations before a balance decision.'],
            'issue_completion': 'No issue is closed automatically; #7/#15 require actual human observations and reviewed conclusions.'}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('sessions', type=Path)
    parser.add_argument('--mode', choices=['paired', 'main'], default='paired')
    parser.add_argument('--source', choices=['human', 'synthetic'], required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args(argv)
    try:
        report = analyze(args.sessions, args.source, args.mode)
    except (StudyError, OSError) as exc:
        print(str(exc), file=sys.stderr)
        return 2
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2), encoding='utf-8')
    print(report['status'])
    return 0 if report['eligible_for_manual_review'] or (args.source == 'synthetic' and report['included_rows']) else 2


if __name__ == '__main__':
    sys.exit(main())
