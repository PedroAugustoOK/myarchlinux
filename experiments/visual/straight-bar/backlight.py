"""Read and adjust the Linux display backlight without elevated privileges."""

import argparse
import json
from pathlib import Path
import subprocess
import sys


BACKLIGHT = Path("/sys/class/backlight")
BRIGHTNESSCTL = "/usr/bin/brightnessctl"
DEVICE_TYPES = {"raw": 0, "platform": 1, "firmware": 2}


def read_number(device, name):
    return int((device / name).read_text().strip())


def device_type(device):
    try:
        return DEVICE_TYPES.get((device / "type").read_text().strip(), 3)
    except OSError:
        return 3


def devices(root):
    for device in sorted(root.glob("*"), key=lambda entry: (device_type(entry), entry.name)):
        try:
            maximum = read_number(device, "max_brightness")
            current = read_number(device, "brightness")
        except (OSError, ValueError):
            continue
        if maximum > 0 and 0 <= current <= maximum:
            yield device, maximum, current


def update(root, step, absolute=None):
    selected = next(devices(root), None)
    if selected is None:
        return {"error": "unavailable"}
    device, maximum, current = selected
    if step or absolute is not None:
        if absolute is not None:
            target = max(1, min(maximum, round(maximum * absolute / 100)))
        else:
            amount = max(1, round(maximum * abs(step) / 100))
            target = max(1, min(maximum, current + (amount if step > 0 else -amount)))
        if target != current:
            try:
                subprocess.run([BRIGHTNESSCTL, "--class", "backlight", "--device", device.name, "set", str(target)],
                               check=True, capture_output=True, timeout=4)
                current = read_number(device, "brightness")
            except FileNotFoundError:
                return {"error": "unavailable"}
            except (OSError, ValueError, subprocess.SubprocessError):
                return {"error": "write-failed"}
    return {"percent": round(100 * current / maximum)}


def serve(root, requests, responses):
    for line in requests:
        try:
            operation, raw_value = line.split()
            value = int(raw_value)
            if operation == "step" and -100 <= value <= 100:
                response = update(root, value)
            elif operation == "absolute" and 0 <= value <= 100:
                response = update(root, 0, value)
            else:
                response = {"error": "unavailable"}
        except ValueError:
            response = {"error": "unavailable"}
        print(json.dumps(response), file=responses, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("step", nargs="?", type=int, help="change in percentage points, or zero to read the current level")
    parser.add_argument("--absolute", type=int, help="set the level to this percentage")
    parser.add_argument("--serve", action="store_true", help="handle one adjustment per line on stdin")
    options = parser.parse_args()
    if options.serve:
        if options.step is not None or options.absolute is not None:
            parser.error("serve takes no adjustment argument")
        serve(BACKLIGHT, sys.stdin, sys.stdout)
        return
    if (options.step is None) == (options.absolute is None):
        parser.error("specify either a step or an absolute percentage")
    if options.step is not None and not -100 <= options.step <= 100:
        parser.error("step must be between -100 and 100")
    if options.absolute is not None and not 0 <= options.absolute <= 100:
        parser.error("absolute percentage must be between 0 and 100")
    print(json.dumps(update(BACKLIGHT, options.step or 0, options.absolute)))


if __name__ == "__main__":
    main()
