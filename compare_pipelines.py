# Compare the layer profiles of the LayNii and FreeSurfer pipelines in the same ROIs.
# Run it in the folder that contains LayNii/ and FreeSurfer/, after both pipelines are done.
# Output: comparison_LayNii_FreeSurfer.png
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

fig, axes = plt.subplots(2, 3, figsize=(15, 8))
for column, roi in enumerate(["rim", "rim_slice_wise", "rim_sulcus"]):
    for row, (contrast, color) in enumerate([("BOLD", "tab:red"), ("VASO", "tab:blue")]):
        laynii = np.loadtxt(f"LayNii/profiles/{roi}_{contrast}_psc.txt")
        freesurfer = np.loadtxt(f"FreeSurfer/profiles/{roi}_{contrast}_psc.txt")

        # common depth axis: 10 layers (centers) and 11 surfaces (borders included)
        laynii_depth = (laynii[:, 0] - 0.5) / 10
        freesurfer_depth = (freesurfer[:, 0] - 1) / 10

        same_depth = np.interp(freesurfer_depth, laynii_depth, laynii[:, 1])
        r = np.corrcoef(same_depth, freesurfer[:, 1])[0, 1]
        print(f"{roi:15s} {contrast}  correlation of the profiles: {r:.2f}")

        ax = axes[row, column]
        ax.plot(laynii_depth, laynii[:, 1], "o-", color=color, label="LayNii")
        ax.plot(freesurfer_depth, freesurfer[:, 1], "s--", color="black", mfc="white", label="FreeSurfer")
        ax.axhline(0, color="gray", lw=0.5)
        ax.set_title(f"{roi}  {contrast}")
        ax.set_xlabel("depth (0 = WM, 1 = CSF)")
        ax.set_ylabel("signal change (%)")
        ax.legend()
fig.tight_layout()
fig.savefig("comparison_LayNii_FreeSurfer.png", dpi=110)
