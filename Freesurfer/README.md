# FreeSurfer + FSL pipeline (VASO and BOLD)

Surface-based layer analysis. Based on the scripts by Anna Blazejewska and Jonathan Polimeni for the October 2025 course ([video](https://www.youtube.com/watch?v=ACMCMQadYaM)); the originals are in `archive/scripts_2025/Freesurfer/`.

## Folder layout

```
FreeSurfer/
  scripts/   the scripts of this folder
  data/      S*_AP_run{1..6}_{cbv,bold}_magnitude1.nii.gz, runs with 200 volumes (noise scans removed)
             S20_VASO_fMRI_PA_bold_magnitude1.nii.gz (reverse phase encoding, for the distortion correction)
             defaced_S15_MPRAGE_UP_0p75_e1_SPM_0p001_20.nii.gz (bias-corrected MPRAGE)
  recon/     recon-all result (already computed)
  other/     design.fsf, design.txt, reg_init.lta, expert_075.txt
  rois/      the rim files of the LayNii pipeline
```

Edit the software paths in `setup.sh`. It is the only file with paths. Then run the scripts in order from the `FreeSurfer` folder: `./scripts/02_surfaces.sh`, and so on.

## Steps

| Script | What it does | Main output |
|---|---|---|
| `01_recon.sh` | surface reconstruction. **Already done**, takes about 3.5 h (Apple M3 Max). | `recon_new/` |
| `02_surfaces.sh` | 11 surfaces from white matter (mid000) to pial (mid010) | `recon/surf/{lh,rh}.mid*` |
| `03_moco_boco.sh` | motion correction within each run, BOLD correction of VASO | `output/{BOLD,VASO}_run*.nii.gz` |
| `04_glm.sh` | FEAT for each run | `output/{BOLD,VASO}_run*_{psc,zstat}.nii.gz` |
| `05_distortion.sh` | EPI distortion from an AP/PA pair (FSL `topup`) | `output/ap_vsm.nii.gz` |
| `06_register.sh` | boundary-based registration of each run, and of the ROI space, to the anatomy, with distortion correction | `output/run*.lta`, `output/run*_vsm.nii.gz` |
| `07_project.sh` | activation maps on the 11 surfaces, average of the runs | `output/surf/` |
| `08_profiles.sh` | LayNii ROIs to the surface, depth profiles and plots | `profiles/` |
| `optional_smoothing.sh` | smoothing within one depth, for display | `output/surf/*.smooth.mgz` |

Steps 6, 7 and 8 print or produce something to look at. Check the registration before you trust the profiles.

## How VASO is processed

Nulled and not-nulled images are acquired alternately, half a TR (1.844 s) apart. Step 3 shifts the BOLD series by half a TR with FSL `slicetimer` and divides: VASO = nulled / BOLD. LayNii does the same with temporal upsampling and `LN_BOCO`. Both contrasts then go through the same GLM, with one exception: the FEAT brain threshold is 0 for VASO. With the usual 10 %, FEAT removes most of the gray matter, because it is darker than the noise outside the brain in the VASO images.

## How the LayNii ROIs are used

The ROIs were drawn at 0.2 mm on the voxel grid of the LayNii pipeline, which aligns all runs to the beginning of run 1. Step 6 therefore registers one early volume of run 1 to the anatomy (`roi.lta`). Step 8 reduces the ROIs to the fMRI resolution, moves them to the middle surface with this registration, and keeps vertices with at least 50 % ROI coverage. A vertex has the same number on every surface, so the same cortical columns are averaged at each depth.

## Distortion correction

The anatomy has no EPI distortions, the fMRI data have. Step 5 measures them with the last volumes of run 3 (AP) and the PA scan that follows. In V1 they vary by about 0.5 mm. The distortion moves with the head, so step 6 moves the shift map to the head position of each run. The map is applied when the surfaces are sampled: the fMRI data are not resampled.

Do not compute the distortion from the PA scan and run 1. The head moved by about 5 mm in between, and this motion looks like a distortion of 4 mm.

## Depth axis in the plots

The FreeSurfer white matter surface (from the MPRAGE) lies higher than the white matter border of the hand-drawn LayNii rims, so the FreeSurfer cortex is thinner. The plots show this: FreeSurfer starts at 10 % and LayNii at -10 % of the cortical depth. The CSF border is 100 % in both. This is a convention for display, not a measurement.

## Differences from the 2025 scripts

- VASO was added.
- EPI distortion correction was added.
- The runs are averaged on the surface. Before, the statistics were resampled to the anatomical volume, averaged, and then projected. Now the maps are interpolated only once.
- z-values are combined as sum / sqrt(number of runs), instead of a fixed-effects model with `cope` and `varcope`.
- The separate linear detrending was removed, because the FEAT high-pass filter covers it.
- The across-run averaging had two errors that stopped it from running (`cd $$1` and a missing argument).
- The commands work on macOS (`seq` and `sed -i` behave differently from Linux).

## Do not align all runs to run 1 with `3dvolreg`

The head moved by about 5 to 6 mm between run 1 and the later runs. `mc-afni2` (3dvolreg) does not find the correct position over this distance on a 24-slice slab: runs 2 to 6 stay misaligned, and the VASO response disappears. FSL `mcflirt` and `mri_coreg` also failed in our test. Registering each run to the anatomy works, and agrees with the LayNii motion correction (`3dAllineate` with a mask) to 0.1 to 0.4 mm on average.

## Software

FreeSurfer 7.4.1 (includes the AFNI motion correction), FSL 6, Python with numpy and matplotlib.
