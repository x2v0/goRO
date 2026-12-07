#!/usr/bin/env bash
set -e

PORT=${1:-8333}
TOKEN=${2:-"secret123"}
URL="http://127.0.0.1:$PORT"

echo "=== Testing REST API on $URL ==="

# 1. Без токена (должен быть 401)
CODE=$(curl -s -o /dev/null -w "%{http_code}" "$URL/api/options")
if [ "$CODE" -ne 401 ]; then echo "FAIL: /api/options without token returned $CODE (expected 401)"; exit 1; fi
echo "PASS: 401 Unauthorized (no token)"

# 2. С токеном в заголовке (должен быть 200)
CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $TOKEN" "$URL/api/options")
if [ "$CODE" -ne 200 ]; then echo "FAIL: /api/options with Bearer token returned $CODE"; exit 1; fi
echo "PASS: 200 OK (Bearer token)"

# 3. С токеном в query (должен быть 200)
CODE=$(curl -s -o /dev/null -w "%{http_code}" "$URL/api/options?token=$TOKEN")
if [ "$CODE" -ne 200 ]; then echo "FAIL: /api/options with query token returned $CODE"; exit 1; fi
echo "PASS: 200 OK (Query token)"

# 4. Проверка /api/files
BODY=$(curl -s -H "Authorization: Bearer $TOKEN" "$URL/api/files")
if [[ "$BODY" != *"test.md"* ]] && [[ "$BODY" != *"[]"* ]]; then
  echo "FAIL: /api/files returned unexpected body: $BODY"
  exit 1
fi
echo "PASS: /api/files responds"

echo "=== ALL TESTS PASSED ==="
