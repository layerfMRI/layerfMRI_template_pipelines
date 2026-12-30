# Compare the early (10-20 s) and late (20-30 s) layer profiles of the three pipelines (rim_sulcus).
# Run it in the folder that contains LayNii/, FreeSurfer/ and BrainVoyager/, after the pipelines are done
# (LayNii and FreeSurfer: steps 9 and 10, BrainVoyager: step 18 of the manual).
# Output: comparison_time_points_three_pipelines.png
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

depth = {"LayNii": np.linspace(-10, 95, 10), "FreeSurfer": np.linspace(10, 100, 11), "BrainVoyager": np.linspace(5, 95, 10)}
style = {"LayNii": dict(color="tab:orange", marker="o"), "FreeSurfer": dict(color="black", marker="s", mfc="white", ls="--"),
         "BrainVoyager": dict(color="tab:blue", marker="^")}


def load(pipeline, contrast, time):
    """layer profile of each run: runs x layers"""
    if pipeline == "BrainVoyager":        # one average of runs 3 to 6. Columns: early, late, post, other, early-late
        table = np.genfromtxt(f"BrainVoyager/profiles/time_points_{contrast}.csv", delimiter=",", skip_header=1)
        sign = -1 if contrast == "VASO" else 1
        return sign * table[:, {"early": 1, "late": 2}[time]][None, :]
    rows = [line.split() for line in open(f"{pipeline}/statistics/time_points.tbl")][1:]
    return np.array([[float(r[4]) for r in rows if r[:3] == [f"R{run}", contrast, time]] for run in range(1, 7)])


fig, axes = plt.subplots(2, 4, figsize=(17, 8.2))
for row, contrast in zip(axes, ["BOLD", "VASO"]):
    differences = {}
    for ax, pipeline in zip(row[1:], depth):
        early, late = load(pipeline, contrast, "early"), load(pipeline, contrast, "late")
        x = depth[pipeline][:early.shape[1]]
        d = early - late
        error = d.std(0, ddof=1) / len(d) ** 0.5 if len(d) > 1 else None
        row[0].errorbar(x, d.mean(0), error, label=pipeline, capsize=0, **style[pipeline])
        differences[pipeline] = (x, d.mean(0))

        # shape of the profile: divided by the area under the curve, here as the mean over the layers
        for profile, color, marker, label in ((early, "#d1495b", "s", "early"), (late, "#00798c", "o", "late")):
            shape = profile / profile.mean(1, keepdims=True)
            error = shape.std(0, ddof=1) / len(shape) ** 0.5 if len(shape) > 1 else None
            ax.errorbar(x, shape.mean(0), error, color=color, marker=marker, label=label)
        ax.set_title(f"{contrast}, {pipeline}: normalized")
        ax.set_ylabel("relative to the mean of the layers")
    row[0].set_title(f"{contrast}: early - late")
    row[0].set_ylabel("difference (%)")
    for ax in row:
        ax.axvspan(0, 100, color="0.94", zorder=0)
        ax.axhline(0, color="gray", lw=0.5)
        ax.set_xticks([0, 50, 100])
        ax.set_xlabel("cortical depth (%), left: WM, right: CSF")
        low, high = ax.get_ylim()
        ax.set_ylim(low, high + 0.32 * (high - low))    # space for the legend
        ax.legend(loc="upper left", fontsize=9)
    x, reference = differences["LayNii"]
    for pipeline in ("FreeSurfer", "BrainVoyager"):
        y = np.interp(differences[pipeline][0], x, reference)
        print(contrast, "early - late, correlation with LayNii:", pipeline, round(np.corrcoef(y, differences[pipeline][1])[0, 1], 2))
fig.text(0.5, 0.01, "Error bars: standard error of the 6 runs. BrainVoyager: average of runs 3 to 6, VASO without the outermost layer.", ha="center")
fig.tight_layout(rect=(0, 0.03, 1, 1))
fig.savefig("comparison_time_points_three_pipelines.png", dpi=90)
