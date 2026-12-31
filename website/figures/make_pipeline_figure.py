"""Website version of the pipeline figure: the pipelines as revised in December 2026.
The version of the submitted OHBM abstract is in ohbm_abstract/figures.

Laid out natively at 1000 px wide (OHBM figure size), so text stays readable at 1:1.
Writes pipeline_figure.svg next to this script. Edit ROWS to change the content.
"""
from pathlib import Path
from xml.sax.saxutils import escape

PIPES = [
    ("LayNii + AFNI", "R. Huber", "#2563a8", "#e8f0fa"),
    ("BrainVoyager", "R. Goebel", "#b4531f", "#fbeee6"),
    ("FreeSurfer + FSL", "A. Blazejewska, J. Polimeni", "#2c7a4f", "#e7f4ec"),
]

# (stage, LayNii, BrainVoyager, FreeSurfer); "|" splits lines
ROWS = [
    ("Runs used",
     "All 6 runs, averaged",
     "Runs 3–6|(runs 1–2: motion)",
     "All 6 runs, averaged|on the surface"),
    ("Motion|correction",
     "AFNI rigid, mask|excludes slab edges",
     "Across + within runs,|one resampling",
     "mc-afni2 to middle|volume of each run"),
    ("Distortion|correction",
     "Not needed:|stays in EPI space",
     "COPE (top-up-like)|with PA scan",
     "FSL topup with PA scan,|shift map for each run"),
    ("Activation",
     "VASO BOLD correction;|GLM + trial average",
     "GLM, Fourier|high-pass filter",
     "VASO BOLD correction;|FSL FEAT GLM"),
    ("Anatomical|reference",
     "Mean VASO (T1-w,|same distortions)",
     "MP2RAGE UNI,|0.75 mm",
     "MPRAGE 0.75 mm,|bias-corrected"),
    ("Segmentation",
     "Manual rim|in ITK-SNAP",
     "Deep-learning|segmentation",
     "recon-all -hires"),
    ("Registration",
     "None needed",
     "BBR to|white-matter mesh",
     "bbregister (BBR),|each run separately"),
    ("Analysis space",
     "Native EPI,|0.2 mm grid",
     "AC-PC,|0.3 mm grid",
     "Cortical surfaces,|no volume resampling"),
    ("Layering",
     "LN2_LAYERS,|equivolume, 10 layers",
     "10 equidistant|depth bins (Laplace)",
     "11 equidistant|surfaces (mris_expand)"),
]

FONT = "Helvetica, Arial, sans-serif"
INK, MUTED, LINE = "#1f2328", "#57606a", "#d0d7de"

W = 1000
M = 22                      # outer margin
LABEL_W = 128
GAP = 10
COL_W = (W - 2 * M - LABEL_W - 2 * GAP) / 3
ROW_H, ROW_GAP = 50, 5

out = []
def text(x, y, s, size=14, weight="normal", fill=INK, anchor="start"):
    lines = s.split("|")
    lh = size * 1.22
    y0 = y - (len(lines) - 1) * lh / 2
    tsp = "".join(
        f'<tspan x="{x:.1f}" y="{y0 + i * lh:.1f}">{escape(l)}</tspan>' for i, l in enumerate(lines))
    out.append(f'<text font-family="{FONT}" font-size="{size}" font-weight="{weight}" '
               f'fill="{fill}" text-anchor="{anchor}" dominant-baseline="middle">{tsp}</text>')

def rect(x, y, w, h, fill, stroke="none", r=7, sw=1.5):
    out.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" '
               f'fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>')

def arrow(x1, y1, x2, y2, color):
    out.append(f'<path d="M{x1:.1f},{y1:.1f} C{x1:.1f},{(y1 + y2) / 2:.1f} {x2:.1f},{(y1 + y2) / 2:.1f} '
               f'{x2:.1f},{y2:.1f}" fill="none" stroke="{color}" stroke-width="2.5" marker-end="url(#ah)"/>')

col_x = [M + LABEL_W + i * (COL_W + GAP) for i in range(3)]
col_cx = [x + COL_W / 2 for x in col_x]
grid_x, grid_w = col_x[0], 3 * COL_W + 2 * GAP

# --- title + shared dataset ---------------------------------------------
y = M + 10
text(M, y, "One template dataset, three expert pipelines", 22, "bold")
y += 28
box_h = 74
rect(grid_x, y, grid_w, box_h, "#f6f8fa", LINE)
text(M, y + box_h / 2, "Shared|input", 15, "bold", MUTED)
chips = [
    ("VASO + BOLD", "3D-EPI, 0.8 mm,|6 runs"),
    ("Anatomy", "MP2RAGE,|MPRAGE (±pTx)"),
    ("T1-w EPI", "distortion-matched,|AP and PA"),
    ("Extras", "phase, PA scan,|noise volumes"),
]
pad = 8
cw = (grid_w - 5 * pad) / 4
for i, (h, b) in enumerate(chips):
    cx = grid_x + pad + i * (cw + pad)
    rect(cx, y + pad, cw, box_h - 2 * pad, "white", LINE, 5, 1)
    text(cx + 10, y + 23, h, 14, "bold")
    text(cx + 10, y + 49, b, 13, fill=MUTED)
data_bottom = y + box_h

# --- pipeline headers ------------------------------------------------------
y = data_bottom + 30
for (name, who, c, _), x, cx in zip(PIPES, col_x, col_cx):
    arrow(cx, data_bottom, cx, y - 3, c)
    rect(x, y, COL_W, 46, c)
    text(cx, y + 16, name, 17, "bold", "white", "middle")
    text(cx, y + 34, who, 13, fill="white", anchor="middle")
y += 46 + 8

# --- stage rows ----------------------------------------------------------
for k, (stage, *cells) in enumerate(ROWS):
    if k % 2 == 0:
        rect(M - 6, y - 2.5, W - 2 * M + 12, ROW_H + 5, "#f6f8fa", r=4)
    text(M, y + ROW_H / 2, stage, 14, "bold")
    for (_, _, c, tint), x, s in zip(PIPES, col_x, cells):
        rect(x, y, COL_W, ROW_H, tint, r=5)
        out.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="5" height="{ROW_H}" fill="{c}"/>')
        text(x + 15, y + ROW_H / 2, s, 14)
    y += ROW_H + ROW_GAP

# --- convergence -----------------------------------------------------------
rows_bottom = y
y += 34
res_w = 560
res_x = grid_x + (grid_w - res_w) / 2
for (_, _, c, _), cx in zip(PIPES, col_cx):
    arrow(cx, rows_bottom, res_x + res_w / 2 + (cx - col_cx[1]) * 0.45, y - 3, c)
rect(res_x, y, res_w, 58, INK, r=9)
text(res_x + res_w / 2, y + 20, "Cortical depth profiles, compared", 18, "bold", "white", "middle")
text(res_x + res_w / 2, y + 41, "BOLD rises toward surface · VASO without superficial bias",
     13.5, fill="#d0d7de", anchor="middle")
text(M, y + 29, "Shared|result", 15, "bold", MUTED)
y += 58 + 24
text(M, y, "Open data (CC BY 4.0): doi:10.5281/zenodo.17298901 · scripts · intermediate files · video tutorials",
     13, fill=MUTED)
H = round(y + 18)

svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'
       '<defs><marker id="ah" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" '
       f'orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{MUTED}"/></marker></defs>'
       f'<rect width="100%" height="100%" fill="white"/>{"".join(out)}</svg>')
dst = Path(__file__).with_name("pipeline_figure.svg")
dst.write_text(svg, encoding="utf-8")
print(dst, W, H)
