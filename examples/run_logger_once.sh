#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python3}"
LOG_FILE="${1:-$ROOT_DIR/examples/logs/key_timestamps.log}"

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

echo "Logger started"
echo "Log file: $LOG_FILE"
echo "Press Ctrl+C to stop"

exec "$PYTHON_BIN" "$ROOT_DIR/listen_single_key.py" "$LOG_FILE"
