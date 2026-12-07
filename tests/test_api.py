#!/usr/bin/env python3
import sys
import urllib.request
import urllib.error
import json

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8333
TOKEN = sys.argv[2] if len(sys.argv) > 2 else "secret123"
BASE = f"http://127.0.0.1:{PORT}"

def check(name, url, headers=None, expected=200):
    req = urllib.request.Request(url, headers=headers or {})
    try:
        with urllib.request.urlopen(req) as res:
            code = res.status
            body = res.read().decode()
    except urllib.error.HTTPError as e:
        code = e.code
        body = e.read().decode()
    except Exception as e:
        print(f"FAIL: {name} - {e}")
        sys.exit(1)

    if code != expected:
        print(f"FAIL: {name} - expected {expected}, got {code}")
        sys.exit(1)
    print(f"PASS: {name}")
    return body

print(f"=== Testing REST API on {BASE} (Python) ===")
check("401 Unauthorized (no token)", f"{BASE}/api/options", expected=401)
check("200 OK (Bearer token)", f"{BASE}/api/options", headers={"Authorization": f"Bearer {TOKEN}"})
check("200 OK (Query token)", f"{BASE}/api/options?token={TOKEN}")

body = check("200 OK (files)", f"{BASE}/api/files", headers={"Authorization": f"Bearer {TOKEN}"})
# Просто проверяем, что вернулся валидный JSON (список)
if not body.strip().startswith("["):
    print(f"FAIL: unexpected /api/files body: {body}")
    sys.exit(1)

print("=== ALL PYTHON TESTS PASSED ===")
