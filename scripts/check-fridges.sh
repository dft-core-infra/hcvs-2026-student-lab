#!/usr/bin/env bash
#
# check-fridges.sh — HCVS 2026 Cloud Lab
#
# Reads a fridge temperature CSV and flags any fridge outside the safe
# range (2 °C – 8 °C).
#
# Usage:
#   ./check-fridges.sh [path/to/fridges.csv]   (default: fridges.csv)
#
# CSV format (header required):
#   fridge_id,location,temperature_c,recorded_at
#
# Exit codes:
#   0 = all fridges in range
#   2 = one or more fridges out of range
#   1 = usage / file error

set -euo pipefail

CSV_FILE="${1:-fridges.csv}"
MIN_TEMP=2
MAX_TEMP=8

if [[ ! -f "$CSV_FILE" ]]; then
  echo "ERROR: file not found: $CSV_FILE" >&2
  echo "Usage: $0 [path/to/fridges.csv]" >&2
  exit 1
fi

echo "Checking fridge temperatures — safe range: ${MIN_TEMP} to ${MAX_TEMP} °C"
echo "Source: $CSV_FILE"
echo "----------------------------------------"

alerts=0

# Columns: fridge_id, location, temperature_c, recorded_at
while IFS=, read -r fridge_id location temp _recorded_at; do
  # Skip header row and empty lines
  if [[ "$fridge_id" == "fridge_id" || -z "$fridge_id" ]]; then
    continue
  fi

  status=$(awk -v t="$temp" -v min="$MIN_TEMP" -v max="$MAX_TEMP" \
    'BEGIN { print (t+0 < min || t+0 > max) ? "ALERT" : "OK" }')

  if [[ "$status" == "ALERT" ]]; then
    echo "ALERT: ${fridge_id} (${location}) is at ${temp} °C — OUT OF RANGE"
    alerts=$((alerts + 1))
  else
    echo "OK:    ${fridge_id} (${location}) is at ${temp} °C"
  fi
done < "$CSV_FILE"

echo "----------------------------------------"
echo "Done: ${alerts} fridge(s) out of range."

if (( alerts > 0 )); then
  exit 2
fi