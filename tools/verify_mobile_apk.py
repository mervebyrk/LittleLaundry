#!/usr/bin/env python3
"""Audit a real QA APK archive. Signature validation is a separate apksigner step."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path
import zipfile

p = argparse.ArgumentParser()
p.add_argument('apk', type=Path)
p.add_argument('--output', type=Path)
p.add_argument('--build-tools', type=Path)
a = p.parse_args()
with zipfile.ZipFile(str(a.apk)) as z:
    names = z.namelist()
    forbidden = [n for n in names if n.startswith(('assets/tools/','assets/docs/','assets/addons/','assets/.local-recovery/')) or n.endswith(('.md','.py'))]
    abis = sorted({n.split('/')[1] for n in names if n.startswith('lib/') and n.endswith('.so')})
    required = ['AndroidManifest.xml', 'assets/project.binary', 'lib/arm64-v8a/libgodot_android.so']
    missing = [n for n in required if n not in names]
    fonts = any('Nunito' in n for n in names)
    arts = any(n.endswith('.ctex') for n in names)
    data = {'apk': a.apk.name, 'bytes': a.apk.stat().st_size, 'sha256': hashlib.sha256(a.apk.read_bytes()).hexdigest(),
            'abis': abis, 'forbidden': forbidden, 'missing': missing, 'font_present': fonts, 'art_present': arts,
            'passed': not forbidden and not missing and fonts and arts and abis == ['arm64-v8a'],
            'device_test_performed': False, 'signature_verified_here': False}
if a.build_tools:
    signing = subprocess.run([str(a.build_tools / 'apksigner'), 'verify', '--verbose', str(a.apk)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=120)
    alignment = subprocess.run([str(a.build_tools / 'zipalign'), '-c', '-P', '16', '4', str(a.apk)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=60)
    data['signature_verified_here'] = signing.returncode == 0
    data['zipalign_16k_verified'] = alignment.returncode == 0
    data['signature_summary'] = signing.stdout.decode('utf-8','replace').splitlines()
    data['passed'] = data['passed'] and signing.returncode == 0 and alignment.returncode == 0
text = json.dumps(data, indent=2)
print(text)
if a.output:
    a.output.parent.mkdir(parents=True, exist_ok=True); a.output.write_text(text, encoding='utf-8')
raise SystemExit(0 if data['passed'] else 1)
