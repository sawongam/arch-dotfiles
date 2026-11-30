#!/usr/bin/env python3
# Wraps waybar-lyric: lyrics are hidden (artist - title shown) until toggled with SIGUSR1

import json
import signal
import subprocess
import sys

show_lyrics = False
last = None


def emit(data):
    out = dict(data)
    out.pop("info", None)
    if not show_lyrics and out.get("alt") == "lyric":
        info = data.get("info", {})
        out["text"] = f"{info.get('artist', '')} - {info.get('title', '')}"
        out["alt"] = "music"
        out["class"] = [c for c in out.get("class", []) if c != "lyric"] + ["music"]
        out.pop("tooltip", None)
    sys.stdout.write(json.dumps(out, ensure_ascii=False) + "\n")
    sys.stdout.flush()


def toggle(*_):
    global show_lyrics
    show_lyrics = not show_lyrics
    if last:
        emit(last)


signal.signal(signal.SIGUSR1, toggle)

proc = subprocess.Popen(
    ["waybar-lyric", "--quiet", "--detailed", "--max-length", "70"],
    stdout=subprocess.PIPE,
    text=True,
)


def stop(*_):
    proc.terminate()
    sys.exit(0)


signal.signal(signal.SIGTERM, stop)
signal.signal(signal.SIGINT, stop)

for line in proc.stdout:
    try:
        last = json.loads(line)
    except json.JSONDecodeError:
        continue
    emit(last)
