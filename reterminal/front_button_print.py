#!/usr/bin/env python3
"""Start a configured Moonraker print when a reTerminal front button is pressed."""

import glob
import json
import os
import select
import struct
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request


EVENT_FORMAT = "llHHI"
EVENT_SIZE = struct.calcsize(EVENT_FORMAT)
EV_KEY = 0x01
KEY_DOWN = 1
KEY_UP = 0


def log(message):
    print(message, flush=True)


def device_name(event_path):
    event_name = os.path.basename(event_path)
    name_path = f"/sys/class/input/{event_name}/device/name"
    try:
        with open(name_path, encoding="utf-8") as handle:
            return handle.read().strip()
    except OSError:
        return ""


def find_button_device():
    configured = os.environ.get("BUTTON_DEVICE", "").strip()
    if configured:
        return configured

    for event_path in sorted(glob.glob("/dev/input/event*")):
        if device_name(event_path) == "gpio_keys":
            return event_path
    raise RuntimeError("gpio_keys input device was not found")


def normalized(value):
    return unicodedata.normalize("NFC", value)


def resolve_gcode_filename(configured_name):
    root = os.environ.get("GCODE_ROOT", "/home/ooe/printer_data/gcodes")
    wanted = normalized(configured_name)
    matches = []
    for directory, _, filenames in os.walk(root):
        for filename in filenames:
            relative = os.path.relpath(os.path.join(directory, filename), root)
            if normalized(relative) == wanted:
                matches.append(relative)

    if not matches:
        raise FileNotFoundError(f"G-code file not found below {root}: {configured_name}")
    if len(matches) > 1:
        raise RuntimeError(f"More than one normalized filename matched: {matches}")
    return matches[0]


def moonraker_request(path, method="GET"):
    base_url = os.environ.get("MOONRAKER_URL", "http://127.0.0.1:7125").rstrip("/")
    request = urllib.request.Request(base_url + path, method=method)
    with urllib.request.urlopen(request, timeout=10) as response:
        return json.loads(response.read().decode("utf-8"))


def start_print(configured_name):
    filename = resolve_gcode_filename(configured_name)
    query = urllib.parse.urlencode({"filename": filename})
    moonraker_request(f"/printer/print/start?{query}", method="POST")
    log(f"Print started: {filename}")


def button_assignments():
    defaults = (("A", 30, "1.gcode"), ("S", 31, "2.gcode"),
                ("D", 32, "3.gcode"), ("F", 33, "4.gcode"))
    assignments = {}
    for name, default_code, default_file in defaults:
        code = int(os.environ.get(f"BUTTON_{name}_CODE", str(default_code)), 0)
        filename = os.environ.get(f"BUTTON_{name}_FILE", default_file).strip()
        if filename:
            assignments[code] = (name, filename)
    return assignments


def run():
    assignments = button_assignments()
    hold_seconds = float(os.environ.get("BUTTON_HOLD_SECONDS", "1.5"))
    if hold_seconds <= 0:
        raise ValueError("BUTTON_HOLD_SECONDS must be greater than zero")
    retry_delay = 2

    while True:
        try:
            event_path = find_button_device()
            summary = ", ".join(
                f"{name}({code})={filename}" for code, (name, filename) in assignments.items()
            )
            log(f"Listening on {event_path}; hold {hold_seconds:g}s: {summary}")
            with open(event_path, "rb", buffering=0) as device:
                retry_delay = 2
                pressed_at = {}
                fired = set()
                while True:
                    now = time.monotonic()
                    deadlines = [
                        started + hold_seconds
                        for code, started in pressed_at.items()
                        if code not in fired
                    ]
                    timeout = max(0, min(deadlines) - now) if deadlines else 30
                    readable, _, _ = select.select([device], [], [], timeout)

                    now = time.monotonic()
                    for code, started in list(pressed_at.items()):
                        if code not in fired and now - started >= hold_seconds:
                            name, filename = assignments[code]
                            fired.add(code)
                            log(f"Long press accepted: {name}")
                            try:
                                start_print(filename)
                            except (OSError, RuntimeError, urllib.error.URLError) as error:
                                log(f"Print start failed: {error}")

                    if not readable:
                        continue
                    data = device.read(EVENT_SIZE)
                    if len(data) != EVENT_SIZE:
                        raise OSError("incomplete input event")
                    _, _, event_type, code, value = struct.unpack(EVENT_FORMAT, data)
                    if event_type != EV_KEY or code not in assignments:
                        continue
                    if value == KEY_DOWN:
                        pressed_at.setdefault(code, time.monotonic())
                    elif value == KEY_UP:
                        pressed_at.pop(code, None)
                        fired.discard(code)
        except (OSError, RuntimeError) as error:
            log(f"Button input unavailable: {error}; retrying in {retry_delay}s")
            time.sleep(retry_delay)
            retry_delay = min(retry_delay * 2, 30)


if __name__ == "__main__":
    try:
        run()
    except KeyboardInterrupt:
        sys.exit(0)
