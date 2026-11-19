#!/usr/bin/env python3
"""Read-only mobile build readiness; never installs tools or prints device IDs."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]

def command(args):
    try:
        r = subprocess.run([str(x) for x in args], stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=20)
        return r.returncode, r.stdout.decode('utf-8', 'replace').strip()
    except (OSError, subprocess.TimeoutExpired):
        return 127, ''

def inspect(args):
    common = command(['git', '-C', ROOT, 'rev-parse', '--git-common-dir'])[1]
    git_dir = Path(common) if common else ROOT / '.git'
    if not git_dir.is_absolute():
        git_dir = ROOT / git_dir
    tools = Path(args.toolchain) if args.toolchain else git_dir.resolve().parent / '.local-recovery/mobile-toolchain'
    godot = Path(args.godot) if args.godot else tools / 'godot/Godot'
    if not godot.exists():
        godot = Path(shutil.which('godot') or '/Applications/Godot.app/Contents/MacOS/Godot')
    code, version = command([godot, '--version'])
    engine_ok = code == 0 and version.startswith('4.6.3.')
    templates = tools / 'godot/editor_data/export_templates/4.6.3.stable'
    sdk = Path(args.android_sdk) if args.android_sdk else tools / 'android-sdk'
    java = os.environ.get('LL_JAVA_SDK') or command(['/usr/libexec/java_home'])[1]
    java_code, java_version = command([Path(java) / 'bin/java', '--version']) if java else (127, '')
    java_match = re.search(r'(?:openjdk|java)\s+(\d+)', java_version)
    java_ok = java_code == 0 and java_match is not None and int(java_match.group(1)) >= 17
    android = {
        'godot_4_6_3': engine_ok,
        'java_17_or_newer': java_ok,
        'adb_available': (sdk / 'platform-tools/adb').is_file(),
        'apksigner_available': (sdk / 'build-tools/35.0.1/apksigner').is_file(),
        'zipalign_available': (sdk / 'build-tools/35.0.1/zipalign').is_file(),
        'platform_36_available': (sdk / 'platforms/android-36/android.jar').is_file(),
        'debug_template_available': (templates / 'android_debug.apk').is_file(),
    }
    android['build_ready'] = all(android.values())
    devices = {'checked': False}
    if args.devices and android['adb_available']:
        exit_code, listing = command([sdk / 'platform-tools/adb', 'devices'])
        states = [line.split()[1] for line in listing.splitlines()[1:] if len(line.split()) >= 2]
        devices = {'checked': exit_code == 0, 'authorized': states.count('device'),
                   'unauthorized': states.count('unauthorized'), 'offline': states.count('offline')}
    xcode_code, xcode_path = command(['xcrun', '--find', 'xcodebuild'])
    preset = (ROOT / 'export_presets.cfg').read_text(encoding='utf-8')
    configured_team = re.search(r'application/app_store_team_id\s*=\s*"([A-Z0-9]{10})"', preset)
    team = os.environ.get('LL_IOS_TEAM_ID', '') or (configured_team.group(1) if configured_team else '')
    ios = {'godot_4_6_3': engine_ok, 'template_available': (templates / 'ios.zip').is_file(),
           'xcodebuild_available': xcode_code == 0 and Path(xcode_path).is_file(),
           'team_id_configured': re.fullmatch('[A-Z0-9]{10}', team) is not None,
           'device_test_performed': False}
    ios['device_build_ready'] = all(ios[k] for k in ['godot_4_6_3','template_available','xcodebuild_available','team_id_configured'])
    return {'engine': version, 'android': android, 'android_devices': devices, 'ios': ios,
            'physical_device_tests_completed': False,
            'note': 'Readiness is not an APK/IPA, signing result, install or device gameplay test.'}

if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('--toolchain')
    p.add_argument('--godot')
    p.add_argument('--android-sdk')
    p.add_argument('--devices', action='store_true')
    p.add_argument('--require', choices=['none','android','ios','both'], default='none')
    p.add_argument('--output')
    args = p.parse_args()
    report = inspect(args)
    rendered = json.dumps(report, indent=2)
    print(rendered)
    if args.output:
        dest = Path(args.output); dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(rendered, encoding='utf-8')
    okay = ((args.require not in ['android','both'] or report['android']['build_ready']) and
            (args.require not in ['ios','both'] or report['ios']['device_build_ready']))
    raise SystemExit(0 if okay else 1)
