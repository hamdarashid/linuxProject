#!/usr/bin/env bash

# Check the HTTP status of the portfolio health endpoint.

set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/healthcheck.log"
URL="${HEALTHCHECK_URL:-http://127.0.0.1/health.txt}"

if [[ "$URL" != http://* && "$URL" != https://* ]]; then
    echo "ERROR: Invalid health-check URL." >&2
    exit 2
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl is not installed." >&2
    exit 2
fi

if ! mkdir -p "$LOG_DIR"; then
    echo "ERROR: Cannot create log directory." >&2
    exit 2
fi

HTTP_CODE="$(curl -sS -o /dev/null \
    -w '%{http_code}' \
    --max-time 10 "$URL" 2>/dev/null || true)"

if [[ "$HTTP_CODE" == "200" ]]; then
    RESULT="PASS"
    EXIT_CODE=0
else
    RESULT="FAIL"
    EXIT_CODE=1
fi

TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

if ! printf '%s result=%s http_status=%s url=%s\n' \
    "$TIMESTAMP" "$RESULT" "$HTTP_CODE" "$URL" >> "$LOG_FILE"; then
    echo "ERROR: Cannot write health-check log." >&2
    exit 2
fi

if [[ "$EXIT_CODE" -eq 0 ]]; then
    echo "SUCCESS: Website is healthy (HTTP $HTTP_CODE)."
else
    echo "ERROR: Website health check failed (HTTP $HTTP_CODE)." >&2
fi

exit "$EXIT_CODE"
