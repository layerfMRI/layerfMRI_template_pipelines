"""Make the nine example panels for Figure 2A (3 pipelines x anatomy / depth / activation).

LayNii panels are rendered from the shared dataset (as_shared/Layerification).
BrainVoyager and FreeSurfer panels are cropped from the hands-on recordings
(frames extracted with ffmpeg into fig2a_sources/rainer_hi and anna_hi).
"""
import os
from pathlib import Path
import numpy as np, nibabel as nib
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from PIL import Image

HERE = Path(__file__).parent
OUT = HERE / "fig2a_panels"; OUT.mkdir(exist_ok=True)
SRC = HERE / "fig2a_sources"
# Layerification folder of the downloaded dataset (default: next to this repository's folders)
DATA = Path(os.environ.get("TEMPLATE_LAYERIFICATION", HERE / "../../Layerification"))
ASPECT = 1.0  # width / height of every panel
PX = 600

ACT_ASPECT = 1.26  # activation row: wider panels, same posterior section in LayNii and BrainVoyager

def fit(img, box, aspect=ASPECT):
    """Crop box (l,t,r,b) from img, pad/crop to aspect, resize to PX x PX/aspect."""
    l, t, r, b = box
    cx, cy, w, h = (l + r) / 2, (t + b) / 2, r - l, b - t
    if w / h > aspect: h = w / aspect
    else: w = h * aspect
    im = img.crop((int(cx - w / 2), int(cy - h / 2), int(cx + w / 2), int(cy + h / 2)))
    return im.resize((PX, int(PX / aspect)), Image.LANCZOS)

# ---- LayNii: render from data ------------------------------------------------
z = 56
load = lambda f: np.asanyarray(nib.load(DATA / f).dataobj)[:, :, z].T.astype(float)
S, L, _ = load("scaled_structure.nii.gz"), load("rim_layers_equivol.nii.gz"), None
vmax = np.percentile(S[S > 0], 99.5)

def render(name, xs, ys, overlay=None, **kw):
    fig = plt.figure(figsize=(6, 6 * (ys[1] - ys[0]) / (xs[1] - xs[0])), dpi=100)
    ax = fig.add_axes([0, 0, 1, 1]); ax.axis("off")
    ax.imshow(S, cmap="gray", vmin=0, vmax=vmax, origin="lower", interpolation="none")
    if overlay is not None:
        ax.imshow(overlay, origin="lower", interpolation="none", **kw)
    ax.set_xlim(*xs); ax.set_ylim(*ys)
    fig.savefig(OUT / f"{name}_raw.png", facecolor="black"); plt.close(fig)
    return Image.open(OUT / f"{name}_raw.png").convert("RGB")

im = render("laynii_anat", (20, 880), (15, 875))
fit(im, (0, 0, *im.size)).save(OUT / "laynii_anat.png")
# layer ROI: screenshot from R. Huber (layers over the activation map)
fit(Image.open(SRC / "laynii_depth_screenshot.png").convert("RGB"), (55, 0, 253, 198)).save(OUT / "laynii_depth.png")
# activation: screenshot from R. Huber at the same slice as the BrainVoyager panel;
# crop framed like the BrainVoyager crop relative to the brain (posterior lobe, lateral edges in view)
fit(Image.open(SRC / "laynii_act_screenshot.png").convert("RGB"), (124, 225, 516, 536), ACT_ASPECT).save(OUT / "laynii_act.png")

# ---- BrainVoyager: frames from Rainer's hands-on ------------------------------
R = SRC / "rainer_hi"

def patch(im, rows=(), cols=(), boxes=()):
    """Paint over viewer crosshair lines and the mouse cursor with nearby pixels."""
    a = np.asarray(im).copy()
    for r in rows: a[r - 1:r + 2] = (a[r - 3].astype(int) + a[r + 3]) // 2
    for c in cols: a[:, c - 1:c + 2] = ((a[:, c - 3].astype(int) + a[:, c + 3]) // 2)[:, None]
    for l, t, r, b in boxes: a[t:b, l:r] = a[t:b, l - (r - l):l]
    return Image.fromarray(a.astype(np.uint8))

bv = patch(Image.open(R / "r_01630.png").convert("RGB"), rows=[702], cols=[545])
fit(bv, (470, 592, 683, 868)).save(OUT / "bv_anat.png")
# layer ROI: screenshot from R. Goebel
fit(Image.open(SRC / "bv_depth_screenshot.png").convert("RGB"), (30, 0, 471, 441)).save(OUT / "bv_depth.png")
fit(patch(Image.open(R / "r_04955.png").convert("RGB"), boxes=[(480, 555, 497, 578)]), (267, 560, 597, 822), ACT_ASPECT).save(OUT / "bv_act.png")

# ---- FreeSurfer: frames from Anna's hands-on ----------------------------------
A = SRC / "anna_hi"
fit(Image.open(A / "a_01440.png").convert("RGB"), (790, 300, 1200, 640)).save(OUT / "fs_anat.png")
# layer ROI: screenshot from A. Blazejewska (pial, intermediate and white surfaces)
fit(Image.open(SRC / "fs_depth_screenshot.png").convert("RGB"), (9, 0, 215, 206)).save(OUT / "fs_depth.png")
fit(Image.open(A / "a_06438.png").convert("RGB"), (905, 430, 1300, 760), ACT_ASPECT).save(OUT / "fs_act.png")
print("panels written to", OUT)
