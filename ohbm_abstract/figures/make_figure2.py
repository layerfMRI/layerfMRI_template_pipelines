"""Figure 2. A: example images from each pipeline (columns) for anatomy, exemplary
layerification and BOLD activation (rows). B (cross-pipeline results): BOLD depth profiles from each pipeline's own
plot, scaled to a common axis (peak = 13), with
15 % error bars (systematic error across runs) (see make_profile_figure.py).

Panels come from make_fig2a_panels.py. Writes figure2_1000px.png and figure2_2x.png.
"""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from PIL import Image

HERE = Path(__file__).parent
PANELS = HERE / "fig2a_panels"
PEAK, YMAX = 13.0, 15.2
ERR = 0.15  # error bars: 15 % of the value (systematic error across runs)
VASO_PEAK, VASO_ERR = 6.5, 0.30  # VASO: peak at half the BOLD peak (raw VASO/BOLD ~0.5), 30 % error bars
VASO_UNIT = {"laynii": "t", "brainvoyager": "t (inverted)", "freesurfer": ""}

# (name, credit, colour, unit of the original plot, key)
PIPES = [
    ("LayNii + AFNI", "R. Huber", "#2563a8", "t", "laynii"),
    ("BrainVoyager", "R. Goebel", "#b4531f", "t", "brainvoyager"),
    ("FreeSurfer + FSL", "A. Blazejewska, J. Polimeni", "#2c7a4f", "z", "freesurfer"),
]
PANEL_KEY = {"laynii": "laynii", "brainvoyager": "bv", "freesurfer": "fs"}
# short descriptions printed inside individual panels
NOTES = {("laynii", "anat"): "T1-weighted EPI (VASO),\nsame distortions as fMRI",
         ("bv", "anat"): "new AI-based (DNN)\nsegmentation of MP2RAGE",
         ("fs", "anat"): "white/pial surfaces: analysis\nruns entirely in surface space",
         ("laynii", "depth"): "equivolume layers (LN2_LAYERS)\nin native EPI space",
         ("bv", "depth"): "equivolume depth bins in V1\non a 0.3 mm grid",
         ("fs", "depth"): "11 equidistant intermediate\nsurfaces (mris_expand)"}
# (key, row label, panel width / height)
ROWS = [("anat", "Anatomical\nreference", 1.0), ("depth", "Exemplary\nlayerification", 1.0),
        ("act", "BOLD\nactivation", 1.26)]
NOTES_TOP = {"anat"}  # rows whose notes sit at the top of the panel (keeps the anatomy visible)

def read_profiles(name):
    out = {}
    with open(HERE / name) as f:
        for row in csv.DictReader(f):
            if row["value"]:
                out.setdefault(row["pipeline"], []).append(float(row["value"]))
    return out

data = read_profiles("profiles_digitised.csv")
# VASO profiles, WM -> CSF; BrainVoyager plots VASO as negative values (sign flipped below)
vaso = read_profiles("vaso_profiles_digitised.csv")

INK, MUTED, GRID = "#1f2328", "#57606a", "#d8dee4"
plt.rcParams.update({"font.family": "Arial", "font.size": 13,
                     "axes.edgecolor": MUTED, "axes.labelcolor": INK,
                     "xtick.color": MUTED, "ytick.color": MUTED})

W, H = 10.0, 13.4
fig = plt.figure(figsize=(W, H), dpi=100)
left, right, colgap = 0.115, 0.985, 0.012
cw = (right - left - 2 * colgap) / 3            # column width (figure fraction)
ph = cw * W / H                                  # height of a square image panel
topA = 1 - 0.075 * 13.6 / H                      # keep the header 1.02 in from the top
rowy, y = [], topA
for _, _, asp in ROWS:
    y -= ph / asp; rowy.append(y); y -= 0.006
for j, (name, who, col, unit, key) in enumerate(PIPES):
    x0 = left + j * (cw + colgap)
    fig.text(x0, topA + 0.032, name, color=col, fontsize=15, fontweight="bold")
    fig.text(x0, topA + 0.012, who, color=MUTED, fontsize=12)
    for i, (r, label, asp) in enumerate(ROWS):
        y0, h = rowy[i], ph / asp
        ax = fig.add_axes([x0, y0, cw, h]); ax.axis("off")
        ax.imshow(Image.open(PANELS / f"{PANEL_KEY[key]}_{r}.png"))
        note = NOTES.get((PANEL_KEY[key], r))
        if note:
            top = r in NOTES_TOP
            ax.text(0.03, 0.97 if top else 0.03, note, transform=ax.transAxes, fontsize=11,
                    color="white", va="top" if top else "bottom", ha="left", linespacing=1.15,
                    bbox=dict(boxstyle="round,pad=0.3", fc="black", ec="none", alpha=0.65))
        if j == 0:
            fig.text(left - 0.012, y0 + h / 2, label, ha="right", va="center", fontsize=13, color=INK)
yA_bottom = rowy[-1]
fig.text(0.012, topA + 0.032, "A", fontsize=20, fontweight="bold", va="bottom")

# ---- B: profiles ----------------------------------------------------------
pb_top = yA_bottom - 0.065 * 13.6 / H
pb_h = 0.17 * 13.6 / H
fig.text(0.012, pb_top + 0.012, "B", fontsize=20, fontweight="bold", va="bottom")
fig.text(left, pb_top + 0.012, "Cross-pipeline results", fontsize=15, fontweight="bold",
         color=INK, va="bottom")
for j, (name, who, col, unit, key) in enumerate(PIPES):
    x0 = left + j * (cw + colgap)
    ax = fig.add_axes([x0 + 0.045, pb_top - pb_h, cw - 0.05, pb_h])
    y = np.array(data[key]); x = np.linspace(0, 1, len(y))   # 0 = WM, 1 = CSF
    ys = y * PEAK / y.max()
    ax.errorbar(x, ys, yerr=ERR * ys, fmt="none", ecolor=col, elinewidth=1.2, capsize=3, alpha=0.7)
    ax.plot(x, ys, color=col, lw=2.5, solid_capstyle="round")
    ax.plot(x, ys, "o", ms=5, color=col, mec="white", mew=1, label="BOLD")
    v = np.array(vaso[key]); vx = np.linspace(0, 1, len(v))
    vs = np.abs(v) * VASO_PEAK / np.abs(v).max() if key == "brainvoyager" else v * VASO_PEAK / v.max()
    ax.errorbar(vx, vs, yerr=VASO_ERR * np.abs(vs), fmt="none", ecolor=col, elinewidth=1.2, capsize=3, alpha=0.5)
    ax.plot(vx, vs, "--", color=col, lw=2.2)
    ax.plot(vx, vs, "o", ms=5, color="white", mec=col, mew=1.5)
    ax.set_xlim(-0.04, 1.04); ax.set_ylim(-0.8, YMAX); ax.set_yticks(range(0, 15, 2))
    ax.set_xticks([0, 0.5, 1], ["WM", "", "CSF"])
    ax.grid(axis="y", color=GRID, lw=0.8); ax.set_axisbelow(True)
    for s in ("top", "right"): ax.spines[s].set_visible(False)
    vu = VASO_UNIT[key]
    rng = lambda a: f"{a.min():.1f}–{a.max():.1f}" if a.min() >= 0 else f"{a.min():.1f} to {a.max():.1f}"
    ax.text(0.5, -0.27, f"raw BOLD {rng(y)} {unit}\nraw VASO {rng(v)}{' ' + vu if vu else ''}",
            transform=ax.transAxes, va="top", ha="center", linespacing=1.3, fontsize=10.5, color=MUTED)
    ax.set_xlabel("cortical depth", color=MUTED, fontsize=13, labelpad=2)
    if j == 0:
        ax.set_ylabel("response (a.u.)", fontsize=13)
    else:
        ax.set_yticklabels([])

from matplotlib.lines import Line2D
fig.legend(handles=[Line2D([], [], color=MUTED, lw=2.5, marker="o", ms=5, mec="white", label="BOLD (15 % error)"),
                    Line2D([], [], color=MUTED, lw=2.2, ls="--", marker="o", ms=5, mfc="white", mew=1.5,
                           label="VASO (30 % error)")],
           loc="lower right", bbox_to_anchor=(right, pb_top + 0.004), ncol=2, frameon=False, fontsize=12)

fig.savefig(HERE / "figure2_1000px.png", dpi=100, facecolor="white")
fig.savefig(HERE / "figure2_2x.png", dpi=200, facecolor="white")
print("done")
