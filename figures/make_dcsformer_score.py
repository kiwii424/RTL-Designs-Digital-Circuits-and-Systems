"""Plot the best cycles x cycle time x area score of each DCSformer version from optimization_log.txt."""
import re
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = Path(__file__).resolve().parent
LOG = HERE.parent / "final_dcsformer" / "optimization_log.txt"
ORDER = ["01", "02", "03", "04", "05", "06", "07", "new", "08", "09", "21", "22", "23"]
INK, INK2, GRID, SURFACE, BLUE, ORANGE = "#0b0b0b", "#52514e", "#e1e0d9", "#fcfcfb", "#2a78d6", "#eb6834"


def parse(text):
    scores, current = {}, None
    for line in text.splitlines():
        head = re.match(r"^(\d\d|new)\b", line)
        if head:
            current = head.group(1)
            continue
        row = re.match(r"^\s+([\d.]+)\s*\*\s*([\d.]+)\s*\*\s*([\d.]+)\s*=", line)
        if current and row:
            a, b, c = (float(x) for x in row.groups())
            scores.setdefault(current, []).append(a * b * c)
    return {v: min(s) for v, s in scores.items()}


best = parse(LOG.read_text())
labels = [v for v in ORDER if v in best]
values = [best[v] / 1e6 for v in labels]

fig, ax = plt.subplots(figsize=(7, 3.6), dpi=100)
fig.patch.set_facecolor(SURFACE)
ax.set_facecolor(SURFACE)
ax.plot(range(len(labels)), values, "-o", color=BLUE, markersize=5, linewidth=1.6, zorder=3)
ax.scatter([len(labels) - 1], [values[-1]], marker="D", s=60, color=ORANGE, zorder=4)
ax.annotate(f"{values[-1]:.0f}M", (len(labels) - 1, values[-1]), textcoords="offset points",
            xytext=(-8, 10), ha="right", fontsize=8, color=INK)
ax.annotate(f"{values[0]:.0f}M", (0, values[0]), textcoords="offset points",
            xytext=(8, -2), ha="left", fontsize=8, color=INK)
ax.set_xticks(range(len(labels)), labels, fontsize=8, color=INK2)
ax.tick_params(axis="y", labelsize=8, colors=INK2)
ax.set_xlabel("Version", fontsize=9, color=INK)
ax.set_ylabel("Cycles x cycle time x area (millions)", fontsize=9, color=INK)
ax.grid(True, color=GRID, linewidth=0.6)
for side in ("top", "right"):
    ax.spines[side].set_visible(False)
for side in ("left", "bottom"):
    ax.spines[side].set_color(INK2)
ax.set_ylim(0, max(values) * 1.1)
fig.tight_layout()
fig.savefig(HERE / "dcsformer_score_by_version.svg", facecolor=SURFACE)
print({v: round(best[v]) for v in labels})
