"""Build Figure 2: BOLD depth profiles from the three pipelines, side by side.

Profiles were digitised from screenshots of each pipeline's own plot
(profiles_digitised.csv). Units differ (LayNii: % signal change, BrainVoyager:
map values, FreeSurfer: z), so each profile is scaled by one factor so that its
peak is PEAK on a shared 0-14 axis. Scaling by a factor keeps the zero point,
so the ratio between deep and superficial values is unchanged.

Writes profile_figure_1000px.png (1000 px wide, OHBM) and profile_figure_2x.png.
"""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).parent
PEAK, YMAX = 13.0, 14.0

# (name, credit, colour, original unit, column in CSV)
PANELS = [
    ("LayNii + AFNI", "R. Huber", "#2563a8", "%", "laynii"),
    ("BrainVoyager", "R. Goebel", "#b4531f", "map value", "brainvoyager"),
    ("FreeSurfer + FSL", "A. Blazejewska, J. Polimeni", "#2c7a4f", "z", "freesurfer"),
]

data = {}
with open(HERE / "profiles_digitised.csv") as f:
    for row in csv.DictReader(f):
        if row["value"]:
            data.setdefault(row["pipeline"], []).append(float(row["value"]))

INK, MUTED, GRID = "#1f2328", "#57606a", "#d8dee4"
plt.rcParams.update({"font.family": "Arial", "font.size": 13,
                     "axes.edgecolor": MUTED, "axes.labelcolor": INK,
                     "xtick.color": MUTED, "ytick.color": MUTED})

fig, axes = plt.subplots(1, 3, figsize=(10, 3.7), dpi=100, sharey=True)
for ax, (name, who, col, unit, key) in zip(axes, PANELS):
    y = np.array(data[key])
    x = np.linspace(0, 1, len(y))          # 0 = WM border, 1 = pial/CSF border
    ys = y * PEAK / y.max()
    ax.plot(x, ys, color=col, lw=2.5, solid_capstyle="round")
    ax.plot(x, ys, "o", ms=5, color=col, mec="white", mew=1)
    ax.set_xlim(-0.04, 1.04)
    ax.set_ylim(0, YMAX)
    ax.set_yticks(range(0, 15, 2))
    ax.set_xticks([0, 0.5, 1], ["WM", "", "CSF"])
    ax.grid(axis="y", color=GRID, lw=0.8)
    ax.set_axisbelow(True)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    ax.set_title(name, fontsize=15, fontweight="bold", color=col, loc="left", pad=22)
    ax.text(0, 1.03, f"{who} · {len(y)} depths", transform=ax.transAxes,
            fontsize=12, color=MUTED, va="bottom")
    ax.text(0.97, 0.05, f"raw range {y.min():.1f}–{y.max():.1f} {unit}",
            transform=ax.transAxes, ha="right", fontsize=12, color=MUTED)
    ax.set_xlabel("cortical depth", color=MUTED, fontsize=13, labelpad=2)
axes[0].set_ylabel("BOLD response (scaled, a.u.)", fontsize=13)

fig.tight_layout(w_pad=2.2)
fig.savefig(HERE / "profile_figure_1000px.png", dpi=100, facecolor="white")
fig.savefig(HERE / "profile_figure_2x.png", dpi=200, facecolor="white")
print("done")
