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

rm -f "$LOG_FILE"

"$PYTHON_BIN" "$ROOT_DIR/listen_single_key.py" "$LOG_FILE" &
LOGGER_PID=$!

cleanup() {
  kill "$LOGGER_PID" 2>/dev/null || true
  wait "$LOGGER_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

sleep 1

if ! "$PYTHON_BIN" -c "from pynput import keyboard; k = keyboard.Controller(); k.press('6'); k.release('6'); k.press(keyboard.Key.enter); k.release(keyboard.Key.enter)"; then
  echo "Warning: failed to simulate test key events" >&2
fi

sleep 1
kill "$LOGGER_PID" 2>/dev/null || true
wait "$LOGGER_PID" 2>/dev/null || true

if [ -f "$LOG_FILE" ]; then
  echo "--- Log tail: $LOG_FILE ---"
  tail -n 10 "$LOG_FILE"
else
  echo "Log file was not created: $LOG_FILE" >&2
  exit 1
fi
