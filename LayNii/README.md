# LayNii + AFNI pipeline (VASO and BOLD)

From raw fMRI runs to layer profiles and statistics, in native fMRI space. No whole-brain anatomy is needed: the mean VASO image has T1 contrast and serves as the anatomical reference.

## Folder layout

The scripts expect this layout and find it on their own. There are no paths to edit.

```
LayNii/
  scripts/   the scripts of this folder
  data/      S*_AP_run{1..6}_{cbv,bold}_magnitude1.nii.gz, raw runs with 202 volumes
             S19, S20: the PA scans (only for the optional distortion correction)
  rois/      rim_sulcus.nii.gz, hand-drawn in a sulcus of V1, right hemisphere
  anatomy/   T1.nii, initial_matrix.txt (only for the optional registration)
```

Run them in order:

```
cd LayNii
./scripts/01_moco.sh
./scripts/02_boco.sh
...
```

## Steps

| Script | What it does | Main output |
|---|---|---|
| `01_moco.sh` | motion correction of all runs to the beginning of run 1 | `output/moco_*.nii.gz` |
| `02_boco.sh` | run average, temporal upsampling, BOLD correction of VASO, quality maps | `output/{BOLD,VASO,structure}.nii.gz` |
| `03_glm.sh` | activation maps | `output/{BOLD,VASO}_{psc,tstat}.nii.gz` |
| `04_upsample.sh` | upsampling to 0.2 mm | `output/scaled_*.nii.gz` |
| manual | draw the rim on `output/scaled_structure.nii.gz` in ITK-SNAP (1 = CSF border, 2 = WM border, 3 = gray matter). Already done. | `rois/rim_sulcus.nii.gz` |
| `05_layers.sh` | 10 equivolume layers | `output/rim_sulcus_layers_equivol.nii.gz` |
| `06_profiles.sh` | layer profiles and plots | `profiles/` |
| `07_profiles_per_run.sh` | one profile per run, for the statistics | `statistics/profiles.tbl` |
| `08_statistics.sh` | do the BOLD and VASO profiles differ? (AFNI PTA) | `statistics/PTA-stat.txt` |

Optional, in `optional/`; no other step depends on them:

| Script | What it does |
|---|---|
| `nordic.sh` | NORDIC denoising before step 1 (MATLAB) |
| `early_late_response.sh` | main response and post-stimulus undershoot without a GLM |
| `distortion_and_registration.sh` | AP/PA distortion correction and registration to the T1 (AFNI, ANTs) |

## Conventions

- `cbv` = blood-nulled images, `bold` = not-nulled images.
- `psc` = percent signal change, `tstat` = t-values.
- VASO maps are multiplied by -1, so activation is positive.
- Layer 1 is next to white matter, layer 10 next to CSF.
- The rim starts deeper than the white matter surface of the FreeSurfer pipeline. The CSF border is about the same. Layer 1 is therefore not the same depth as the first FreeSurfer surface.

## Software

AFNI (tested with 25.0.07) and LayNii 2. Python is not needed.

Step 8 uses PTA, which is part of AFNI and runs on R. If R packages are missing, install them with the AFNI command `rPkgsInstall -pkgs 'mgcv,data.table,ggplot2'`. The optional scripts need MATLAB (NORDIC) or ANTs (registration).

The scripts used at the October 2025 course are in `archive/scripts_2025/`.
