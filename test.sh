#!/usr/bin/env sh
set -eu

health="$(curl --retry 20 --retry-connrefused --retry-delay 1 -fsS http://127.0.0.1:8080/health)"
printf '%s\n' "$health" | grep -q '"status": "healthy"'

headers="$(curl -fsS -D - -o /dev/null http://127.0.0.1:8080/)"
printf '%s\n' "$headers" | grep -qi '^X-Content-Type-Options: nosniff'

printf '%s\n' "PASS: Nginx reached the application by container name."
printf '%s\n' "PASS: /health returned healthy JSON."
printf '%s\n' "PASS: Nginx returned the X-Content-Type-Options security header."
