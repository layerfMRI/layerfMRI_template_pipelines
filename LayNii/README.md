# LayNii + AFNI pipeline (VASO and BOLD)

From raw fMRI runs to layer profiles and statistics, in native fMRI space. No whole-brain anatomy is needed: the mean VASO image has T1 contrast and serves as the anatomical reference.

**Start here: [open the manual](https://layerfmri.github.io/layerfMRI_template_pipelines/LayNii/LayNii_manual.html)** in your browser. It shows each step with the command, a picture of the result and how to check it. The file is `LayNii_manual.html` (GitHub does not display it here; download it to use it offline).

**Data:** `LayNii.zip` from [Zenodo](https://doi.org/10.5281/zenodo.17298901), [Harvard Dataverse](https://doi.org/10.7910/DVN/UPJZZS), [Dropbox](https://www.dropbox.com/scl/fo/xx72q9om8tx2lg785j9ux/ADBT4UmsvyEd2_UKCJhCeag?rlkey=n7i91qrasicp4m6npub22xt3y&dl=0) or [Google Drive](https://drive.google.com/drive/folders/18joR_Kvil9OK13lZNMmbfOj_WYnETxqU?usp=sharing).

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
| `09_time_points.sh` | layer profiles at three time points of the response: early, late, post-stimulus | `statistics/time_points.tbl` |
| `10_compare_time_points.sh` | differences between the time points, also for profiles normalized by their area (AFNI PTA, R) | `profiles/rim_sulcus_time_points.png` |

Optional, in `optional/`; no other step depends on them:

| Script | What it does |
|---|---|
| `nordic.sh` | NORDIC denoising before step 1 (MATLAB) |
| `early_late_response.sh` | main response and post-stimulus undershoot without a GLM |
| `distortion_and_registration.sh` | AP/PA distortion correction and registration to the T1 (AFNI, ANTs) |

## Comparing conditions (steps 9 and 10)

Most layer-fMRI studies do not interpret a single profile. They compare the profiles of two conditions. This dataset has only one task, so steps 9 and 10 use three parts of the response like three conditions:

| Condition | Time |
|---|---|
| `early` | 10 to 20 s after stimulus onset |
| `late` | 20 to 30 s after stimulus onset |
| `post` | 11 to 18 s after the end of the stimulus (undershoot) |

The time points are set at the top of `09_time_points.sh`, in volumes of 1.844 s. Change them there and run both steps again to try others.

`profiles/rim_sulcus_time_points.png` shows from left to right:

1. the response curves of deep, middle and upper layers,
2. the profiles at the three time points,
3. the difference early - late,
4. early and late, normalized by the area under the curve. This removes the response strength and leaves the shape of the profile.

`statistics/time_points_differences.txt` has the numbers. Each of the 10 layers has a paired t-test over the 6 runs. The line `slope` tests whether the difference depends on the layer. The PTA results answer the same question with a smooth curve instead of a line. Their p-values can be too small, because PTA treats neighboring layers as independent.

Compare panels 3 and 4. A difference that grows towards the surface can mean that one response is just stronger, because BOLD is largest there. The normalized profiles show whether the shape is different, too.

## Conventions

- `cbv` = blood-nulled images, `bold` = not-nulled images.
- `psc` = percent signal change, `tstat` = t-values.
- VASO maps are multiplied by -1, so activation is positive.
- Layer 1 is next to white matter, layer 10 next to CSF.
- The rim starts deeper than the white matter surface of the FreeSurfer pipeline. The CSF border is about the same. Layer 1 is therefore not the same depth as the first FreeSurfer surface.

## Disk space

20 GB of free space: 4 GB for the input data, 10 GB for the results, and some space for temporary files. The software needs another 3 GB (AFNI, R, LayNii).

## Software

AFNI (tested with 25.0.07) and LayNii 2. Python is not needed.

Steps 8 and 10 use PTA, which is part of AFNI and runs on R. If R packages are missing, install them with the AFNI command `rPkgsInstall -pkgs 'mgcv,data.table,ggplot2'`. The optional scripts need MATLAB (NORDIC) or ANTs (registration).

The scripts used at the October 2025 course are in `archive/scripts_2025/`.
