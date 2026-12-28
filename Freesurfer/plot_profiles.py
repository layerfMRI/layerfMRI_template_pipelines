# Plot the BOLD and VASO layer profiles of one ROI.
# Usage: python3 plot_profiles.py profiles/rim   -> profiles/rim.png
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

roi = sys.argv[1]
fig, axes = plt.subplots(1, 2, figsize=(9, 3.5))
for ax, stat, label in zip(axes, ["psc", "zstat"], ["signal change (%)", "z-value"]):
    for contrast, color in [("BOLD", "tab:red"), ("VASO", "tab:blue")]:
        profile = np.loadtxt(f"{roi}_{contrast}_{stat}.txt")
        ax.plot(profile[:, 0], profile[:, 1], "o-", color=color, label=contrast)
    ax.axhline(0, color="gray", lw=0.5)
    ax.set_xlabel("depth (left: WM, right: CSF)")
    ax.set_ylabel(label)
axes[0].legend()
fig.suptitle(roi)
fig.tight_layout()
fig.savefig(roi + ".png", dpi=150)
