#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python3}"
LOG_FILE="${2:-$ROOT_DIR/examples/logs/demo.log}"
DURATION="${1:-10}"

echo "Recording for $DURATION seconds to $LOG_FILE"
echo "Press Ctrl+C to stop early if needed"

mkdir -p "$(dirname -- "$LOG_FILE")"

if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "Python not found: $PYTHON_BIN" >&2
  exit 1
fi

if ! "$PYTHON_BIN" -c "import pynput" >/dev/null 2>&1; then
  echo "Missing dependency: pynput" >&2
  echo "Install it with: $PYTHON_BIN -m pip install pynput" >&2
  exit 1
fi

"$PYTHON_BIN" "$ROOT_DIR/listen_single_key.py" "$LOG_FILE" &
LOGGER_PID=$!
REMAINING="$DURATION"

cleanup() {
  kill "$LOGGER_PID" 2>/dev/null || true
  wait "$LOGGER_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

while [ "$REMAINING" -gt 0 ]; do
  sleep 1
  REMAINING=$((REMAINING - 1))
done
