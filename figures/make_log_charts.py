"""Charts from the optimization logs of HW4, HW5 and the online test."""
import re
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
OUT = Path(__file__).resolve().parent
INK, INK2, GRID, SURFACE, BLUE, ORANGE, MUTED = "#0b0b0b", "#52514e", "#e1e0d9", "#fcfcfb", "#2a78d6", "#eb6834", "#898781"


def style(ax):
    ax.set_facecolor(SURFACE)
    ax.grid(True, color=GRID, linewidth=0.6)
    ax.tick_params(labelsize=8, colors=INK2)
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    for side in ("left", "bottom"):
        ax.spines[side].set_color(INK2)


def new(w=7, h=3.6):
    fig, ax = plt.subplots(figsize=(w, h), dpi=100)
    fig.patch.set_facecolor(SURFACE)
    style(ax)
    return fig, ax


def hw4():
    """Best cycle time x cycles x area per version; cycles come from the 'x N' factor."""
    text = (ROOT / "hw4_motion_estimation" / "optimization_log.txt").read_text()
    best, version, cycle, mult = {}, None, None, 1
    for line in text.splitlines():
        head = re.match(r"^(\d\d)\b", line)
        if head:
            version, cycle = head.group(1), None
            continue
        c = re.search(r"cycle(?: time)?\s*=?\s*([\d.]+)(?:\s*\*\s*(\d+))?", line)
        if c and "slack" not in line and "voilated" not in line:
            cycle, mult = float(c.group(1)), int(c.group(2) or 1)
            continue
        a = re.search(r"ar[ea]a\s*=\s*([\d.]+)", line)
        if a and cycle and version:
            score = cycle * mult * float(a.group(1))
            best[version] = min(best.get(version, score), score)
            cycle = None
    versions = sorted(best)
    fig, ax = new()
    ax.plot(range(len(versions)), [best[v] for v in versions], "-o", color=BLUE, markersize=5, linewidth=1.6)
    ax.scatter([len(versions) - 1], [best[versions[-1]]], marker="D", s=60, color=ORANGE, zorder=4)
    ax.set_yscale("log")
    ax.set_xticks(range(len(versions)), versions)
    ax.set_xlabel("Version", fontsize=9, color=INK)
    ax.set_ylabel("Cycle time x cycles x area (log)", fontsize=9, color=INK)
    for i, v in enumerate(versions):
        if v in ("01", "07", "08", versions[-1]):
            ax.annotate(f"{best[v]:,.0f}", (i, best[v]), textcoords="offset points", xytext=(4, 7), fontsize=7, color=INK)
    fig.tight_layout()
    fig.savefig(OUT / "hw4_score_by_version.svg", facecolor=SURFACE)
    return {v: round(best[v]) for v in versions}


def hw5():
    """Version 04 cycle-time sweep: area against cycle time, score on a second axis."""
    text = (ROOT / "hw5_mips" / "optimization_log.txt").read_text()
    block = re.split(r"(?m)^04\s*$", text, maxsplit=1)[1]
    rows = [tuple(float(x) for x in m) for m in re.findall(r"([\d.]+)\s*\*\s*(\d+)\s*\*\s*([\d.]+)", block)]
    rows.sort()
    ct = [r[0] for r in rows]
    area = [r[2] for r in rows]
    score = [r[0] * r[1] * r[2] / 1e6 for r in rows]
    fig, ax = new()
    ax.plot(ct, area, "-o", color=BLUE, markersize=5, linewidth=1.6, label="Area")
    ax.set_xlabel("Cycle time", fontsize=9, color=INK)
    ax.set_ylabel("Area", fontsize=9, color=BLUE)
    ax2 = ax.twinx()
    ax2.plot(ct, score, "--s", color=ORANGE, markersize=5, linewidth=1.4, label="Score")
    ax2.set_ylabel("Cycle time x cycles x area (millions)", fontsize=9, color=ORANGE)
    ax2.tick_params(labelsize=8, colors=INK2)
    for side in ("top",):
        ax2.spines[side].set_visible(False)
    ax.set_xticks(ct)
    ax.annotate("1.7 violated timing", (1.8, area[0]), textcoords="offset points", xytext=(4, -16), fontsize=7, color=MUTED)
    fig.tight_layout()
    fig.savefig(OUT / "hw5_cycle_time_sweep.svg", facecolor=SURFACE)
    return list(zip(ct, area, score))


def online():
    """Latency against area for the 8 versions; product is the score."""
    text = (ROOT / "online_test_2024" / "optimization_log.txt").read_text()
    rows, version = [], None
    for line in text.splitlines():
        head = re.match(r"^(\d\d)\s*(\(.*\))?", line)
        if head:
            version = head.group(1)
            continue
        m = re.match(r"^\s+([\d.]+)\s*\*\s*([\d.]+)\s*=", line)
        if m and version:
            rows.append((version, float(m.group(1)), float(m.group(2))))
    fig, ax = new(7, 4)
    lat = [r[1] for r in rows]
    area = [r[2] / 1000 for r in rows]
    best = min(rows, key=lambda r: r[1] * r[2])
    ax.plot(lat, area, "-", color=GRID, linewidth=1.2, zorder=1)
    for v, l, a in rows:
        hit = v == best[0]
        ax.scatter([l], [a / 1000], s=60 if hit else 30, marker="D" if hit else "o", color=ORANGE if hit else BLUE, zorder=3)
        ax.annotate(v, (l, a / 1000), textcoords="offset points", xytext=(5, 4), fontsize=8, color=INK)
    ax.set_xlabel("Latency", fontsize=9, color=INK)
    ax.set_ylabel("Area (thousands)", fontsize=9, color=INK)
    fig.tight_layout()
    fig.savefig(OUT / "online_test_latency_area.svg", facecolor=SURFACE)
    return rows


print(hw4())
print(hw5())
print(online())
