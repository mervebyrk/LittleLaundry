#!/usr/bin/env python3
# coding: utf-8
"""Launch one fresh, isolated human-study session. Never invent observations."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--participant', required=True, choices=['P%02d' % n for n in range(1, 9)])
    parser.add_argument('--arm', required=True, choices=['M', 'A', 'B'])
    parser.add_argument('--session', required=True)
    parser.add_argument('--lang', choices=['tr', 'en'], default='tr')
    parser.add_argument('--reduced-motion', action='store_true')
    parser.add_argument('--output', type=Path, default=Path('/tmp/little-laundry-baseline-study'))
    parser.add_argument('--godot', default='/Applications/Godot.app/Contents/MacOS/Godot')
    args = parser.parse_args(argv)
    if not re.fullmatch(r'[A-Za-z0-9_-]{1,40}', args.session):
        parser.error('session must contain only 1-40 letters, digits, _ or -')
    root = Path(__file__).resolve().parent.parent
    tracked_kit = subprocess.run(['git', '-C', str(root), 'ls-files', '--error-unmatch',
                                  'tools/baseline_study_fixture.gd', 'tools/preview_baseline_study.gd'],
                                 stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if tracked_kit.returncode:
        parser.error('Study tools must be committed before recording a reproducible session.')
    revision = subprocess.check_output(['git', '-C', str(root), 'rev-parse', 'HEAD']).decode('ascii').strip()
    tracked_changes = subprocess.check_output(['git', '-C', str(root), 'status', '--porcelain', '--untracked-files=no'])
    if tracked_changes.strip():
        parser.error('Tracked changes exist; use a committed study build so build_sha is reproducible.')
    folder = args.output.resolve() / args.participant / args.session / args.arm
    try:
        folder.mkdir(parents=True, exist_ok=False)
    except FileExistsError:
        parser.error('Session folder already exists; use a fresh session ID. Previous data was preserved.')
    (folder / 'session.json').write_text(json.dumps({
        'participant_id': args.participant, 'session_id': args.session, 'arm': args.arm,
        'build_sha': revision, 'fixture_version': 'baseline-main-v1' if args.arm == 'M' else 'baseline-v1', 'language': args.lang,
        'motion': 'reduced' if args.reduced_motion else 'normal', 'human_results': False,
    }, indent=2), encoding='utf-8')
    command = [args.godot, '--path', str(root), '--rendering-driver', 'opengl3',
               '--rendering-method', 'gl_compatibility', '--log-file', str(folder / 'godot.log'),
               '--script', 'res://tools/preview_baseline_study.gd', '--',
               '--study-folder=' + str(folder), '--arm=' + args.arm, '--lang=' + args.lang]
    if args.reduced_motion:
        command.append('--reduced-motion')
    print('Fixture session: ' + str(folder), flush=True)
    print('No human measurement has been recorded. Use the observer form.', flush=True)
    return subprocess.call(command)


if __name__ == '__main__':
    sys.exit(main())
