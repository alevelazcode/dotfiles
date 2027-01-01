"""Control RGB lighting: OpenRGB SDK server (127.0.0.1:6742) for most devices, plus the
L-Connect 3 service API (127.0.0.1:11021) for Lian Li wireless fans (UNI FAN SL V3),
which OpenRGB can't reach.

Usage (via uv, no global Python needed):
    uv run --no-project --with openrgb-python python -I rgb.py list
    uv run --no-project --with openrgb-python python -I rgb.py theme mako
    uv run --no-project --with openrgb-python python -I rgb.py color 00FF66
    uv run --no-project --with openrgb-python python -I rgb.py off

Runs at logon from the scheduled task "OpenRGB Mako" (OpenRGB 1.1 ignores SDK profile saves).
The L-Connect service stores the fan setting itself and reapplies it when it starts.
"""
import json
import sys
import time
import urllib.request
from pathlib import Path
from openrgb import OpenRGBClient
from openrgb.utils import RGBColor

# Final Fantasy VII "Mako" palette, tuned for LEDs (pure green reads lime on LEDs,
# so the main tone carries a touch of blue).
THEMES = {
    "mako": {
        "main": "00FF66",        # Mako
        "deep": "00FF30",        # Mako reactor core
        "stream": "00FFB4",      # Lifestream
    },
}


def hex2rgb(h: str) -> RGBColor:
    h = h.lstrip("#")
    return RGBColor(int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def lerp(a: RGBColor, b: RGBColor, t: float) -> RGBColor:
    return RGBColor(*(round(x + (y - x) * t) for x, y in ((a.red, b.red), (a.green, b.green), (a.blue, b.blue))))


def gradient(n: int, a: RGBColor, b: RGBColor) -> list[RGBColor]:
    if n <= 1:
        return [a] * n
    # there and back: deep -> stream -> deep, so loops (fans) have no seam
    return [lerp(a, b, 1 - abs(2 * i / (n - 1) - 1)) for i in range(n)]


def set_mode(dev) -> None:
    names = [m.name.lower() for m in dev.modes]
    for wanted in ("direct", "static"):
        if wanted in names:
            dev.set_mode(names.index(wanted))
            return


def paint(dev, colors_for_zone) -> None:
    set_mode(dev)
    for z in dev.zones:
        n = len(z.leds)
        if n:
            z.set_colors(colors_for_zone(z, n), fast=True)
    dev.show()


LCONNECT_API = "http://127.0.0.1:11021/"
# Wireless devices bound to the L-Wireless receiver (written by L-Connect 3).
LCONNECT_BINDINGS = Path(r"C:\ProgramData\Lian-Li\L-Connect 3\slv3\config\BindingSet.Config")


def lianli_static(c: RGBColor) -> str:
    """Static color on every bound Lian Li wireless fan group via L-Connect's
    "merge lighting" action (same request its UI sends). Enum values from L-Connect 3
    v2.2.1 (slv3.models): MergeMode 3 = StaticColor, Scope 2 = All, Speed 5 = L3,
    Brightness 255 = L5. Undo: POST ?action=RestoreWMergeLightingEffect."""
    try:
        macs = [d["MacStr"] for d in sorted(json.loads(LCONNECT_BINDINGS.read_text()), key=lambda d: d["iSort"])]
    except (OSError, ValueError, KeyError):
        return "Lian Li: no bound devices found"
    body = {
        "PortOrderList": macs, "DirectionList": [0] * len(macs),
        "MergeMode": 3, "Scope": 2, "Speed": 5, "Direction": 0, "Brightness": 255,
        "Color": [{"A": 255, "R": c.red, "G": c.green, "B": c.blue}],
    }
    req = urllib.request.Request(LCONNECT_API + "?action=SetWMergeLightingEffect",
                                 data=json.dumps(body).encode(), method="POST",
                                 headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            ok = r.read().strip() == b"true"
    except OSError as e:
        return f"Lian Li: L-Connect service not reachable ({e})"
    return f"Lian Li: {len(macs)} fan groups {'ok' if ok else 'REJECTED'}"


def connect(timeout: float = 120) -> OpenRGBClient:
    """At logon the OpenRGB service may still be detecting devices: retry."""
    deadline = time.monotonic() + timeout
    while True:
        try:
            client = OpenRGBClient("127.0.0.1", 6742, "claude-rgb")
            if client.devices:
                return client
            client.disconnect()
        except (ConnectionError, OSError, TimeoutError):
            pass
        if time.monotonic() > deadline:
            raise SystemExit("OpenRGB server not reachable on 127.0.0.1:6742")
        time.sleep(3)


def main(argv: list[str]) -> int:
    cmd, arg = (argv[1:] + [None, None])[:2]
    if cmd not in ("list", "off", "color", "theme"):
        print(__doc__)
        return 1
    if cmd == "color":
        try:
            c = hex2rgb(arg or "")
        except ValueError:
            raise SystemExit("usage: rgb color RRGGBB")
    if cmd == "theme" and arg not in THEMES:
        raise SystemExit(f"usage: rgb theme {{{'|'.join(THEMES)}}}")
    # the logon task waits for the service to finish detecting devices; by hand, fail fast
    client = connect(timeout=120 if cmd == "theme" else 10)

    if cmd == "list":
        for i, d in enumerate(client.devices):
            zones = ", ".join(f"{z.name}:{len(z.leds)}" for z in d.zones)
            print(f"[{i}] {d.name} ({d.type.name}) modes={[m.name for m in d.modes]} zones=[{zones}]")
        try:
            for b in json.loads(LCONNECT_BINDINGS.read_text()):
                print(f"[L-Connect] Lian Li wireless {b['MacStr']} (type {b['iType']})")
        except (OSError, ValueError, KeyError):
            pass
        return 0

    if cmd == "off":
        black = RGBColor(0, 0, 0)
        for d in client.devices:
            paint(d, lambda z, n: [black] * n)
        print(lianli_static(black))
    elif cmd == "color":
        for d in client.devices:
            paint(d, lambda z, n: [c] * n)
        print(lianli_static(c))
    else:  # theme
        t = THEMES[arg]
        main_c, deep, stream = (hex2rgb(t[k]) for k in ("main", "deep", "stream"))
        for d in client.devices:
            kind = d.type.name
            if kind in ("DRAM", "COOLER", "FAN", "LEDSTRIP"):
                paint(d, lambda z, n: gradient(n, deep, stream))
            else:
                paint(d, lambda z, n: [main_c] * n)
        print(lianli_static(main_c))
    print("ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
