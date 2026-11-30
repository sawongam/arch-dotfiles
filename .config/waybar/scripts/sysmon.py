#!/usr/bin/env python3
"""Waybar cpu/memory module with per-application tooltip.
Usage: sysmon.py cpu|mem
mem: one-shot, run by waybar on an interval.
cpu: long-running. Prints one JSON line every CPU_EVERY seconds (bar number from
/proc/stat). The per-app tooltip is rebuilt every TIP_EVERY ticks (it needs a
full /proc scan), so it can lag the number by up to CPU_EVERY seconds.
Processes are grouped by name (chromium, etc.)."""
import os, sys, json, time, glob

mode = sys.argv[1] if len(sys.argv) > 1 else "cpu"
TOP = 8
CPU_EVERY = 3   # seconds between bar updates
TIP_EVERY = 2   # rebuild tooltip every N bar updates (2 -> every 6 s)
ncpu = os.cpu_count() or 1

def out(text, tip, cls=""):
    print(json.dumps({"text": text, "tooltip": tip, "class": cls}), flush=True)

def name_of(pid):
    try:
        with open(f"/proc/{pid}/comm") as f:
            return f.read().strip()
    except OSError:
        return None

CPU_ICON = ""  # same glyph as the original native cpu module
MEM_ICON = ""  # same glyph as the original native memory module

def fmt_mem(mib):
    # MiB under 1000, GB from 1000 MB up (1 GB = 1024 MiB)
    return f"{mib / 1024:.1f} GB" if mib >= 1000 else f"{mib:.0f} MB"

def pad(rows, fmt):
    w = max((len(n) for n, _ in rows), default=0)
    return "\n".join(f"{n:<{w}}  {fmt(v):>9}" for n, v in rows)

if mode == "mem":
    info = {}
    with open("/proc/meminfo") as f:
        for l in f:
            k, v = l.split(":")
            info[k] = int(v.split()[0])
    total = info["MemTotal"]; used = total - info["MemAvailable"]
    pct = round(used * 100 / total)
    groups = {}
    for d in glob.glob("/proc/[0-9]*"):
        try:
            with open(d + "/statm") as f:
                rss = int(f.read().split()[1]) * 4  # pages -> KiB (4K pages)
            n = name_of(d.rsplit("/", 1)[1])
            if n: groups[n] = groups.get(n, 0) + rss
        except (OSError, IndexError):
            pass
    rows = sorted(((n, v / 1024) for n, v in groups.items()), key=lambda x: -x[1])[:TOP]
    tip = f"Memory: {fmt_mem(used / 1024)} / {fmt_mem(total / 1024)}\n\n" + pad(rows, fmt_mem)
    out(f"{MEM_ICON} {pct}%", tip)
    sys.exit()

# ---- cpu (long-running) ----
def read_total():
    with open("/proc/stat") as f:
        p = list(map(int, f.readline().split()[1:]))
    return sum(p), p[3] + p[4]  # total, idle(+iowait)

def read_procs():
    procs = {}
    for d in glob.glob("/proc/[0-9]*"):
        try:
            with open(d + "/stat") as f:
                s = f.read()
            r = s.rsplit(")", 1)[1].split()
            procs[d.rsplit("/", 1)[1]] = int(r[11]) + int(r[12])
        except (OSError, IndexError):
            pass
    return procs

def build_rows(prev_procs, procs, dt):
    groups = {}
    for pid, t in procs.items():
        d = t - prev_procs.get(pid, t)
        if d > 0:
            n = name_of(pid)
            if n: groups[n] = groups.get(n, 0) + d
    # per-app % of total CPU capacity (same scale as the bar number)
    return sorted(((n, 100 * v / dt) for n, v in groups.items()), key=lambda x: -x[1])[:TOP]

out(f"{CPU_ICON} …", "Collecting data…")
prev_total, prev_idle = read_total()
tip_total, tip_procs = prev_total, read_procs()
rows = []
tick = 0
try:
    while True:
        time.sleep(CPU_EVERY)
        total, idle = read_total()
        dt = (total - prev_total) or 1
        usage = 100 * (1 - (idle - prev_idle) / dt)
        prev_total, prev_idle = total, idle
        if tick % TIP_EVERY == 0:
            procs = read_procs()
            rows = build_rows(tip_procs, procs, (total - tip_total) or 1)
            tip_total, tip_procs = total, procs
        tip = f"CPU: {usage:.0f}% ({ncpu} threads)\n\n" + pad(rows, lambda v: f"{v:.1f}%")
        out(f"{CPU_ICON} {usage:.0f}%", tip)
        tick += 1
except (BrokenPipeError, KeyboardInterrupt):
    sys.exit()
