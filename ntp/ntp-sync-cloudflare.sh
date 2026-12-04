#!/bin/bash
set -euo pipefail
LOG_TAG="ntp-sync"

try_sntp() {
  local host="$1"
  # Capture output; treat timeout / clock select failed / nonzero as failure
  local out rc
  set +e
  out=$(/usr/bin/sntp -sS "$host" 2>&1)
  rc=$?
  set -e
  printf '%s\n' "$out"
  if [[ $rc -ne 0 ]]; then
    return 1
  fi
  if printf '%s\n' "$out" | grep -Eqi 'Timeout|Clock select failed|Exchange failed|Timescale mismatch'; then
    # Some failures still exit 0 — treat as fail if no usable offset line
    if ! printf '%s\n' "$out" | grep -Eq '^[+-][0-9]'; then
      return 1
    fi
    # Offset line exists but exchange failed messages present — still fail over
    if printf '%s\n' "$out" | grep -Eqi 'Timeout|Clock select failed'; then
      return 1
    fi
  fi
  return 0
}

if try_sntp time.cloudflare.com; then
  exit 0
fi
echo "$LOG_TAG: cloudflare failed, trying time.nist.gov" >&2
if try_sntp time.nist.gov; then
  exit 0
fi
echo "$LOG_TAG: all NTP sources failed" >&2
exit 1
