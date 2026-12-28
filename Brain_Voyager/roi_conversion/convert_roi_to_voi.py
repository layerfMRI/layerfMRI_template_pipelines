"""Convert the LayNii region of interest to BrainVoyager. Not needed for the tutorial:
the result, rim_sulcus.voi, is already provided. This script documents how it was made.

    python convert_roi_to_voi.py rim_sulcus.nii.gz BOLD_mean.nii.gz ..._AP_vdm.map ..._WM_GM_CLN.vmr rim_sulcus.voi

Each voxel of the BrainVoyager segmentation (ACPC space, 0.3 mm) is followed back to the ROI:
  1. ACPC 0.3 mm  -> functional voxel, run 3, distortion corrected  (acpc03_to_fmr.txt)
  2. corrected    -> measured position                              (displacement map from COPE)
  3. run 3        -> run 1, where the ROI was drawn                 (run3_to_run1.aff12.txt, AFNI 3dAllineate)
  4. take the label of the ROI there. Keep the voxel if it is inside the ROI and grey matter.

Matrix 1 combines the IA, BBR and ACPC transformations. It was fitted so that it reproduces the
VTC file of BrainVoyager (r = 0.989) and differs by 0.15 mm on average from the composed matrices.
Needs numpy, scipy and nibabel.
"""
import os, sys
import numpy as np, nibabel as nib
from scipy.ndimage import map_coordinates

NX, NY, NZ = 226, 224, 24                    # functional matrix
here = os.path.dirname(os.path.abspath(__file__))
roi_file, mean_file, vdm_file, vmr_file, out_file = sys.argv[1:]

# displacement map: 41 bytes header, then for each slice an index (2 bytes) and the values
raw, size = open(vdm_file, "rb").read(), NX * NY * 4 + 2
vdm = np.stack([np.frombuffer(raw[41 + i * size + 2: 41 + (i + 1) * size], "<f4").reshape(NY, NX) for i in range(NZ)])
# segmentation: 8 bytes header, 512 x 512 x 512 voxels, order z y x, 100 = grey matter
vmr = np.frombuffer(open(vmr_file, "rb").read()[8: 8 + 512 ** 3], "u1").reshape(512, 512, 512)

roi = nib.load(roi_file)
labels = np.asarray(roi.dataobj).astype(int)
acpc_to_fmr = np.loadtxt(os.path.join(here, "acpc03_to_fmr.txt"))
motion = np.vstack([np.loadtxt(os.path.join(here, "run3_to_run1.aff12.txt")), [0, 0, 0, 1]])
lps = np.diag([-1, -1, 1, 1.0])              # AFNI matrices use LPS, nibabel uses RAS
fmr_to_roi = np.linalg.inv(roi.affine) @ lps @ motion @ lps @ nib.load(mean_file).affine

z, y, x = np.where(vmr == 100)
near = (x > 380) & (x < 490) & (y > 180) & (y < 300) & (z > 170) & (z < 260)      # box around the sulcus
points = np.c_[x, y, z][near]
f = np.c_[points, np.ones(len(points))] @ acpc_to_fmr.T
measured_y = f[:, 1] + map_coordinates(vdm, [f[:, 2], f[:, 1], f[:, 0]], order=1, mode="nearest")
# the y axis of the BrainVoyager NIfTI files is reversed compared with the LayNii files
q = np.c_[f[:, 0], NY - 1 - measured_y, f[:, 2], np.ones(len(f))] @ fmr_to_roi.T
points = points[map_coordinates(labels, q[:, :3].T, order=0, cval=0) > 0]
points = points[np.lexsort((points[:, 2], points[:, 1], points[:, 0]))]

with open(out_file, "w") as out:
    out.write("\nFileVersion:                4\n\nReferenceSpace:             ACPC\n\n")
    for axis in "XYZ": out.write(f"OriginalVMRResolution{axis}:     0.3\n")
    for axis in "XYZ": out.write(f"OriginalVMROffset{axis}:         0\n")
    out.write("OriginalVMRFramingCubeDim:  512\n\nLeftRightConvention:        1\n\n"
              "SubjectVOINamingConvention: <SUBJ>_<VOI>\n\n\nNrOfVOIs:                   1\n\n\n"
              f"NameOfVOI:  rim_sulcus\nColorOfVOI: 0 200 255\n\nNrOfVoxels: {len(points)}\n")
    out.writelines("%d %d %d\n" % tuple(p) for p in points)
    out.write("\n\nNrOfVOIVTCs: 0\n")
print(len(points), "voxels written to", out_file)
