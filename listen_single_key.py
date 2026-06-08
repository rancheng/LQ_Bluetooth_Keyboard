from datetime import datetime, timezone
import argparse
import json
import os
import time

from pynput import keyboard

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))
DEFAULT_LOG = os.path.join(ROOT_DIR, "examples", "logs", "key_timestamps.log")

TARGETS = {
    keyboard.KeyCode.from_char("6"): "6",
    keyboard.Key.enter: "enter",
}


def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="milliseconds")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log", nargs="?", default=DEFAULT_LOG)
    parser.add_argument("--append", action="store_true", default=True)
    args = parser.parse_args()

    pressed: dict[str, int] = {}
    file = open(args.log, "a" if args.append else "w", encoding="utf-8")

    def emit(payload: dict):
        line = json.dumps(payload, ensure_ascii=False)
        print(line, flush=True)
        file.write(line + "\n")
        file.flush()

    emit({
        "event": "listener_started",
        "keys": ["6", "enter"],
        "time": now_iso(),
        "log": args.log,
    })

    def on_press(key):
        target = TARGETS.get(key)
        if target is None:
            return
        if target in pressed:
            return
        ns = time.perf_counter_ns()
        pressed[target] = ns
        emit({
            "event": "down",
            "key": target,
            "time": now_iso(),
            "perf_counter_ns": ns,
        })

    def on_release(key):
        target = TARGETS.get(key)
        if target is None:
            return
        ns = time.perf_counter_ns()
        payload = {
            "event": "up",
            "key": target,
            "time": now_iso(),
            "perf_counter_ns": ns,
        }
        start_ns = pressed.pop(target, None)
        if start_ns is not None:
            payload["hold_ms"] = round((ns - start_ns) / 1_000_000, 3)
        emit(payload)

    with keyboard.Listener(on_press=on_press, on_release=on_release) as listener:
        listener.join()


if __name__ == "__main__":
    main()
