# Compare the layer profiles of the LayNii and FreeSurfer pipelines in the same ROI (rim_sulcus).
# Run it in the folder that contains LayNii/ and FreeSurfer/, after both pipelines are done.
# Output: comparison_LayNii_FreeSurfer.png
#
# The two pipelines define the white matter border differently:
#   LayNii      rim drawn by hand on the mean VASO image. It starts deeper.
#   FreeSurfer  white matter surface from the MPRAGE. It lies higher, so this cortex is thinner.
# The depth axis shows this: LayNii starts at -10 % and FreeSurfer at 10 %. The CSF border is
# the same in both (100 %). The numbers are a convention for display, not a measurement.
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

laynii_depth = np.linspace(-10, 95, 10)       # 10 layers. The outer layer ends at 100 %, its center is at 95 %
freesurfer_depth = np.linspace(10, 100, 11)   # 11 surfaces. The last one is the pial surface

fig, axes = plt.subplots(1, 2, figsize=(11, 4.9))
for ax, contrast, color in zip(axes, ["BOLD", "VASO"], ["tab:red", "tab:blue"]):
    laynii = np.loadtxt(f"LayNii/profiles/rim_sulcus_{contrast}_psc.txt")[:, 1]
    freesurfer = np.loadtxt(f"FreeSurfer/profiles/rim_sulcus_{contrast}_psc.txt")[:, 1]

    r = np.corrcoef(np.interp(freesurfer_depth, laynii_depth, laynii), freesurfer)[0, 1]
    print(f"{contrast}  correlation of the profiles: {r:.2f}")

    ax.axvspan(0, 100, color="0.94", zorder=0)
    ax.axhline(0, color="gray", lw=0.5)
    ax.plot(laynii_depth, laynii, "o-", color=color, label="LayNii")
    ax.plot(freesurfer_depth, freesurfer, "s--", color="black", mfc="white", label="FreeSurfer")
    ax.set_title(contrast)
    ax.set_xticks([-10, 10, 50, 100])
    ax.set_xlabel("cortical depth (%), left: white matter, right: CSF")
    ax.set_ylabel("signal change (%)")
    ax.legend()
fig.text(0.5, 0.02, "Different white matter borders. LayNii: rim drawn on the VASO image, starts at -10 %. FreeSurfer: white\n"
         "matter surface from the MPRAGE, starts at 10 %. Same CSF border (100 %).", ha="center", fontsize=10)
fig.tight_layout(rect=(0, 0.1, 1, 1))
fig.savefig("comparison_LayNii_FreeSurfer.png", dpi=110)
