# Figures that compare the LayNii and FreeSurfer pipelines.
# Run it in the folder that contains LayNii/ and FreeSurfer/, after both pipelines
# and FreeSurfer/scripts/optional_convert_roi.sh (ROI space) are done.
#
# Output: comparison_activation_maps.png        BOLD and VASO maps of both pipelines, same slice
#         comparison_segmentation_rim_sulcus.png   FreeSurfer surfaces and LayNii layers
#         comparison_zvalues_across_runs.png    two ways to combine the FreeSurfer runs
import numpy as np
import nibabel as nib
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.collections import LineCollection
from nibabel.affines import apply_affine
from nibabel.freesurfer import read_geometry, read_label
from scipy.ndimage import map_coordinates


def load(name):
    return np.nan_to_num(nib.load(name).get_fdata().squeeze())


def sample(volume, voxels, order=1):
    return map_coordinates(volume, voxels.T, order=order)


# --- coordinates --------------------------------------------------------------------
# "Anatomy" means voxels of recon/mri/orig.mgz. A registration (.lta) is rigid,
# the shift map (_vsm) adds the EPI distortion along the second axis.
orig = nib.load("FreeSurfer/recon/mri/orig.mgz")


def read_lta(name):
    lines = open(name).read().split("\n")
    start = [i for i, line in enumerate(lines) if line.startswith("1 4 4")][0] + 1
    return np.array([line.split() for line in lines[start:start + 4]], float)


def anatomy_to_epi(points, image):
    voxels = apply_affine(np.linalg.inv(read_lta(f"FreeSurfer/output/{image}.lta")), points)
    voxels[:, 1] += sample(load(f"FreeSurfer/output/{image}_vsm.nii.gz"), voxels)
    return voxels


def epi_to_anatomy(voxels, image):
    shift_map = load(f"FreeSurfer/output/{image}_vsm.nii.gz")
    undistorted = voxels.astype(float)
    for _ in range(5):    # invert the distortion
        undistorted[:, 1] = voxels[:, 1] - sample(shift_map, undistorted)
    return apply_affine(read_lta(f"FreeSurfer/output/{image}.lta"), undistorted)


def surface(name):
    vertices, triangles = read_geometry(f"FreeSurfer/recon/surf/{name}")
    return apply_affine(np.linalg.inv(orig.header.get_vox2ras_tkr()), vertices), triangles


# --- 1. activation maps, FreeSurfer runs moved to the LayNii space --------------------
slice_number = 12
structure = load("LayNii/output/structure.nii.gz")
nx, ny, nz = structure.shape
grid = np.indices((nx, ny)).reshape(2, -1).T
grid = np.c_[grid, np.full(len(grid), slice_number)]
anatomy = epi_to_anatomy(grid, "roi")

fig, axes = plt.subplots(2, 2, figsize=(12, 9.95))
for row, (contrast, limit) in enumerate([("BOLD", 8), ("VASO", 4)]):
    runs = [sample(load(f"FreeSurfer/output/{contrast}_run{run}_psc.nii.gz"), anatomy_to_epi(anatomy, f"run{run}"))
            for run in range(1, 7)]
    maps = {"LayNii": load(f"LayNii/output/{contrast}_psc.nii.gz")[..., slice_number],
            "FreeSurfer/FSL": np.mean(runs, 0).reshape(nx, ny)}
    for ax, (name, activation) in zip(axes[row], maps.items()):
        ax.imshow(structure[..., slice_number].T, cmap="gray", origin="lower", vmin=0.1, vmax=0.9)
        ax.imshow(np.ma.masked_inside(activation, -limit / 4, limit / 4).T, cmap="RdBu_r", origin="lower",
                  vmin=-limit, vmax=limit, alpha=0.85, interpolation="nearest")
        ax.set(xlim=(60, 185), ylim=(22, 125), xticks=[], yticks=[])
        ax.text(0.02, 0.97, f"{contrast}, {name}  (color range +/-{limit} %)", transform=ax.transAxes,
                fontsize=15, va="top", weight="bold", bbox=dict(fc="w", ec="none", alpha=0.85))
fig.subplots_adjust(0, 0, 1, 1, 0.01, 0.01)
fig.savefig("comparison_activation_maps.png", dpi=80)

# --- 2. segmentation: FreeSurfer surfaces and LayNii layers in rim_sulcus -------------
layers = load("LayNii/output/rim_sulcus_layers_equivol.nii.gz")
scaled = nib.load("LayNii/output/scaled_structure.nii.gz")
z = int(np.bincount(np.argwhere(layers > 0)[:, 2]).argmax())
x0, y0 = np.argwhere(layers[..., z] > 0).mean(0).astype(int) - 48
patch = np.asarray(scaled.dataobj[x0:x0 + 96, y0:y0 + 96, z])


def cut(name):
    """lines where a surface crosses the slice, in voxels of the 0.2 mm grid"""
    vertices, triangles = surface(name)
    near = np.linalg.norm(anatomy_to_epi(vertices, "roi") - [(x0 + 48) / 4, (y0 + 48) / 4, z / 4], axis=1) < 40
    voxels = (anatomy_to_epi(vertices, "roi") + 0.5) * np.array([0.79646, 0.79646, 0.8]) / 0.2 - 0.5
    lines = []
    for corners in voxels[triangles[near[triangles].all(1)]]:
        height = corners[:, 2] - z
        points = [corners[a] + (corners[b] - corners[a]) * height[a] / (height[a] - height[b])
                  for a, b in [(0, 1), (1, 2), (2, 0)] if height[a] * height[b] < 0]
        if len(points) == 2:
            lines.append(np.array(points)[:, :2])
    return lines


white, pial = cut("rh.white"), cut("rh.pial")
extent = (x0 - 0.5, x0 + 95.5, y0 - 0.5, y0 + 95.5)
fig, axes = plt.subplots(1, 3, figsize=(15, 5.6))
for ax, title in zip(axes, ["mean VASO image", "FreeSurfer: white and pial surface", "LayNii: 10 layers, and FreeSurfer surfaces"]):
    ax.imshow(patch.T, cmap="gray", origin="lower", extent=extent, vmin=0.2, vmax=0.7)
    if "LayNii" in title:
        ax.imshow(np.ma.masked_equal(layers[x0:x0 + 96, y0:y0 + 96, z], 0).T, cmap="viridis", origin="lower",
                  extent=extent, alpha=0.7, interpolation="nearest")
    if "FreeSurfer" in title:
        ax.add_collection(LineCollection(white, colors="yellow", lw=2.5))
        ax.add_collection(LineCollection(pial, colors="red", lw=2.5))
    ax.set(xlim=extent[:2], ylim=extent[2:], xticks=[], yticks=[])
    ax.set_title(title, fontsize=14)
fig.text(0.5, 0.02, "Yellow: white matter surface, red: pial surface. LayNii layers: dark = deep, bright = superficial. "
         "The borders are defined differently.", ha="center", fontsize=12)
fig.tight_layout(rect=(0, 0.05, 1, 1))
fig.savefig("comparison_segmentation_rim_sulcus.png", dpi=80)

# --- 3. two ways to combine the runs, V1 vertices of the right hemisphere --------------
middle = surface("rh.mid005")[0]
v1 = middle[read_label("FreeSurfer/recon/label/rh.V1_exvivo.thresh.label")]
in_slab = anatomy_to_epi(v1, "roi")[:, 2]
v1 = v1[(in_slab > 2) & (in_slab < 21)]

fig, axes = plt.subplots(1, 2, figsize=(11, 5.4))
for ax, (contrast, sign, color) in zip(axes, [("BOLD", 1, "tab:red"), ("VASO", -1, "tab:blue")]):
    cope, varcope, z_run = [], [], []
    for run in range(1, 7):
        voxels = anatomy_to_epi(v1, f"run{run}")
        stats = f"FreeSurfer/output/{contrast}_run{run}.feat/stats"
        cope.append(sign * sample(load(f"{stats}/cope1.nii.gz"), voxels, 0))
        varcope.append(sample(load(f"{stats}/varcope1.nii.gz"), voxels, 0))
        z_run.append(sign * sample(load(f"{stats}/zstat1.nii.gz"), voxels, 0))
    valid = (np.array(varcope) > 0).all(0)
    fixed_effects = (np.mean(cope, 0)[valid] / np.sqrt(np.mean(varcope, 0)[valid] / 6))
    combined_z = np.sum(z_run, 0)[valid] / np.sqrt(6)
    print(contrast, "r = %.3f, vertices: %d" % (np.corrcoef(fixed_effects, combined_z)[0, 1], valid.sum()))
    ax.plot(fixed_effects, combined_z, ".", color=color, ms=4, alpha=0.4)
    ax.axline((0, 0), slope=1, color="black", ls="--", lw=1)
    ax.set_title(f"{contrast}, {valid.sum()} vertices in V1", fontsize=14)
    ax.set_xlabel("t-value, fixed effects over 6 runs")
    ax.set_ylabel("z-value, sum over 6 runs / sqrt(6)")
fig.tight_layout()
fig.savefig("comparison_zvalues_across_runs.png", dpi=90)
