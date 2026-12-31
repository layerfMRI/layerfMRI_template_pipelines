# FreeSurfer + FSL pipeline (VASO and BOLD)

Surface-based layer analysis. The scripts were rewritten in December 2026. The original course scripts by Anna Blazejewska and Jonathan Polimeni are in [`archive/scripts_2025/Freesurfer/`](https://github.com/layerfMRI/layerfMRI_template_pipelines/tree/main/archive/scripts_2025/Freesurfer) on GitHub.

**Start here: [open the manual](https://layerfmri.github.io/layerfMRI_template_pipelines/Freesurfer/FreeSurfer_manual.html)** in your browser. It shows each step with the command, a picture of the result and how to check it. The file is `FreeSurfer_manual.html` (GitHub does not display it here; download it to use it offline).

**Data:** `FreeSurfer.zip` from [Zenodo](https://doi.org/10.5281/zenodo.17298901), [Harvard Dataverse](https://doi.org/10.7910/DVN/UPJZZS), [Dropbox](https://www.dropbox.com/scl/fo/xx72q9om8tx2lg785j9ux/ADBT4UmsvyEd2_UKCJhCeag?rlkey=n7i91qrasicp4m6npub22xt3y&dl=0) or [Google Drive](https://drive.google.com/drive/folders/18joR_Kvil9OK13lZNMmbfOj_WYnETxqU?usp=sharing).

## Folder layout

```
FreeSurfer/
  scripts/   the scripts of this folder
  data/      S*_AP_run{1..6}_{cbv,bold}_magnitude1.nii.gz, runs with 200 volumes (noise scans removed)
             S20_VASO_fMRI_PA_bold_magnitude1.nii.gz (reverse phase encoding, for the distortion correction)
             defaced_S15_MPRAGE_UP_0p75_e1_SPM_0p001_20.nii.gz (bias-corrected MPRAGE)
  recon/     recon-all result (already computed)
  other/     design.fsf, design.txt, reg_init.lta, expert_075.txt
  rois/      rh.rim_sulcus.label, the ROI on the surface (ready to use)
             rim_sulcus.nii.gz, the same ROI in fMRI space (only for optional_convert_roi.sh)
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
| `06_register.sh` | boundary-based registration of each run to the anatomy, with distortion correction | `output/run*.lta`, `output/run*_vsm.nii.gz` |
| `07_project.sh` | activation maps on the 11 surfaces, average of the runs | `output/surf/` |
| `08_profiles.sh` | depth profiles in the ROI, and plots | `profiles/` |
| `09_time_points.sh` | depth profiles at three time points of the response: early, late, post-stimulus | `statistics/time_points.tbl` |
| `10_compare_time_points.sh` | differences between the time points, also for profiles normalized by their area | `profiles/rim_sulcus_time_points.png`, `statistics/time_points_differences.txt` |
| `optional_convert_roi.sh` | how the ROI was made; needed only for a new ROI or a new `recon-all` | `output/rh.rim_sulcus.label` |
| `optional_smoothing.sh` | smoothing within one depth, for display | `output/surf/*.smooth.mgz` |

Steps 6, 7 and 8 print or produce something to look at. Check the registration before you trust the profiles.

## Comparing conditions (steps 9 and 10)

Most layer-fMRI studies do not interpret a single profile. They compare the profiles of two conditions. This dataset has only one task, so steps 9 and 10 use three parts of the response like three conditions:

| Condition | Time |
|---|---|
| `early` | 10 to 20 s after stimulus onset |
| `late` | 20 to 30 s after stimulus onset |
| `post` | 11 to 18 s after the end of the stimulus (undershoot) |

The time points are set at the top of `09_time_points.sh`, in volumes of 3.688 s (therefore 11 to 22 s and 22 to 30 s). Change them there and run both steps again to try others.

`profiles/rim_sulcus_time_points.png` shows from left to right:

1. the response curves of deep, middle and upper depths,
2. the profiles at the three time points,
3. the difference early - late,
4. early and late, normalized by the area under the curve. This removes the response strength and leaves the shape of the profile.

`statistics/time_points_differences.txt` has the numbers. Each of the 11 depths has a paired t-test over the 6 runs. The line `slope` tests whether the difference depends on the depth.

Compare panels 3 and 4. A difference that grows towards the surface can mean that one response is just stronger, because BOLD is largest there. The normalized profiles show whether the shape is different, too.

## How VASO is processed

Nulled and not-nulled images are acquired alternately, half a TR (1.844 s) apart. Step 3 shifts the BOLD series by half a TR with FSL `slicetimer` and divides: VASO = nulled / BOLD. LayNii does the same with temporal upsampling and `LN_BOCO`. Both contrasts then go through the same GLM, with one exception: the FEAT brain threshold is 0 for VASO. With the usual 10 %, FEAT removes most of the gray matter, because it is darker than the noise outside the brain in the VASO images.

## The ROI

`rois/rh.rim_sulcus.label` is ready to use. It contains 554 vertices of the right hemisphere, in the same sulcus of V1 as the hand-drawn ROI of the LayNii pipeline. You do not need to run the LayNii pipeline.

A vertex has the same number on every surface, so the same cortical columns are averaged at each depth. The vertex numbers belong to the `recon/` folder that comes with the data. If you run your own `recon-all`, make a new label with `optional_convert_roi.sh`.

## Distortion correction

The anatomy has no EPI distortions, the fMRI data have. Step 5 measures them with the last volumes of run 3 (AP) and the PA scan that follows. In V1 they vary by about 0.5 mm. The distortion moves with the head, so step 6 moves the shift map to the head position of each run. The map is applied when the surfaces are sampled: the fMRI data are not resampled.

Do not compute the distortion from the PA scan and run 1. The head moved by about 5 mm in between, and this motion looks like a distortion of 4 mm.

## White matter border

The FreeSurfer white matter surface (from the MPRAGE) lies higher than the white matter border of the hand-drawn LayNii rim. The CSF border is about the same. The first FreeSurfer surface is therefore not the same depth as LayNii layer 1.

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

## Disk space

50 GB of free space: 4 GB for the input data, 35 GB for the results, and some space for temporary files. The software needs another 22 GB (FreeSurfer 14 GB, FSL 8 GB).

## Software

- FreeSurfer 7.4.1, with a license file. It contains the AFNI motion correction (`3dvolreg.afni`). A separate AFNI installation is not needed.
- FSL 6.
- macOS only: XQuartz, which `3dvolreg.afni` needs.
- `tcsh`, which FreeSurfer needs. It is part of macOS; on Linux it may have to be installed.

LayNii, ANTs, Python, SPM and MATLAB are not needed. The SPM bias correction of the MPRAGE is already done.
