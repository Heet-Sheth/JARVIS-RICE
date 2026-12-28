#!/usr/bin/env bash
python3 - << 'PY' | wofi --dmenu --prompt "Live Shortcuts..." --width 640 --height 460 --insensitive --cache-file /dev/null
import json, subprocess

MODS = [
    (64, "Super"),
    (4,  "Ctrl"),
    (8,  "Alt"),
    (1,  "Shift"),
]

try:
    raw = subprocess.check_output(["hyprctl", "binds", "-j"], text=True)
    binds = json.loads(raw)
except Exception as e:
    print(f"Error reading hyprctl binds: {e}")
    raise SystemExit(1)

rows = []
for b in binds:
    mask = b.get("modmask", 0)
    mods = [name for bit, name in MODS if mask & bit]
    key = b.get("key", "")
    if not key:
        continue
    combo = " + ".join(mods + [key])
    disp = b.get("dispatcher", "")
    arg = b.get("arg", "").strip()
    action = f"{disp} {arg}".strip() if arg else disp
    rows.append((combo, action))

# Deduplicate and sort for clean scanning
seen = set()
for combo, action in sorted(rows):
    line = f"{combo:<26} → {action}"
    if line not in seen:
        seen.add(line)
        print(line)
PY
