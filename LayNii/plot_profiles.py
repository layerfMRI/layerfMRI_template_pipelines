# Plot the BOLD and VASO layer profiles of one ROI.
# Usage: python3 plot_profiles.py profiles/rim   -> profiles/rim.png
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

roi = sys.argv[1]

# The rim starts deeper than the FreeSurfer white matter surface: the layers start at -10 %.
# The outer layer ends at the CSF border (100 %), its center is at 95 %.
# This is a convention to show the different border definitions, see compare_pipelines.py.
depth = np.linspace(-10, 95, 10)    # 10 layers

fig, axes = plt.subplots(1, 2, figsize=(9, 3.5))
for ax, stat, label in zip(axes, ["psc", "tstat"], ["signal change (%)", "t-value"]):
    for contrast, color in [("BOLD", "tab:red"), ("VASO", "tab:blue")]:
        profile = np.loadtxt(f"{roi}_{contrast}_{stat}.txt")
        ax.plot(depth, profile[:, 1], "o-", color=color, label=contrast)
    ax.axhline(0, color="gray", lw=0.5)
    ax.set_xlabel("cortical depth (%), left: WM, right: CSF")
    ax.set_xticks([-10, 10, 50, 100])
    ax.set_xlim(-16, 106)
    ax.set_ylabel(label)
axes[0].legend()
fig.suptitle(roi)
fig.tight_layout()
fig.savefig(roi + ".png", dpi=150)
