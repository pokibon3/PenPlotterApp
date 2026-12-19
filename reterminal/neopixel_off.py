#!/usr/bin/env python3
"""Turn off the Klipper-controlled NeoPixel chain through Moonraker."""

import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request


def main():
    base_url = os.environ.get("MOONRAKER_URL", "http://127.0.0.1:7125").rstrip("/")
    script = "SET_LED LED=board_neopixel RED=0 GREEN=0 BLUE=0 SYNC=0 TRANSMIT=1"
    query = urllib.parse.urlencode({"script": script})
    request = urllib.request.Request(
        f"{base_url}/printer/gcode/script?{query}", method="POST"
    )
    with urllib.request.urlopen(request, timeout=5) as response:
        payload = json.loads(response.read().decode("utf-8"))
    if "error" in payload:
        raise RuntimeError(payload["error"])
    print("NeoPixel off command sent", flush=True)


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, ValueError, urllib.error.URLError) as error:
        print(f"Failed to turn off NeoPixel: {error}", file=sys.stderr, flush=True)
        sys.exit(1)
